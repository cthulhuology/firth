\ Register-level gfx1151 float math. Load rdna_asm.f first.
\ No haiku vocabulary, model stack, allocator, ELF loader or dispatch dependency.
\ All register arguments are plain VGPR indices (not 256+ source encodings).
\ Unless stated otherwise, dst and work registers must be distinct from inputs
\ and each other. Inputs are preserved; VCC_LO is caller-clobbered by predicates.
package rdna-math
public

\ Basic arithmetic, and reciprocal-based division retained from the prototype.
: rdna-fadd, ( dst a b -- ) >r vgpr? 256 + r> 3 vop2, ;
: rdna-fsub, ( dst a b -- ) >r vgpr? 256 + r> 4 vop2, ;
: rdna-fmul, ( dst a b -- ) >r vgpr? 256 + r> 8 vop2, ;
: rdna-fdiv, ( dst a b work -- )
   {: target a b work :}
   work b vgpr? 256 + 42 vop1, target a work rdna-fmul, ;

\ Bit operations preserve signed-zero and NaN payload bits where appropriate.
: rdna-fabs, ( dst a -- ) 255 swap 27 vop2, $7fffffff d, ;
: rdna-fnegate, ( dst a -- ) 255 swap 29 vop2, $80000000 d, ;
: rdna-sqrt, ( dst a -- ) vgpr? 256 + 51 vop1, ;
\ Hardware round toward positive infinity, shared by all frontends.
: rdna-ceil, ( dst a -- ) vgpr? 256 + 34 vop1, ;
: rdna-floor, ( dst a -- ) vgpr? 256 + 36 vop1, ;
: rdna-fract, ( dst a -- ) vgpr? 256 + 32 vop1, ;

\ Float32 radian reduction matching the existing GLSL mod(x,2*pi) shader:
\ q=floor(x*float32(1/(2*pi))); r=fma(-q,float32(2*pi),x).
\ Keeping the subtraction fused preserves the remainder at large inputs.
\ This is float32-period compatibility, not an all-range correctly rounded libm.
: rdna-wrap-radians, ( dst a work -- )
   {: target a work :}
   work $3e22f983 v-literal, target a work rdna-fmul,
   target target rdna-floor, work $40c90fdb v-literal,
   target target work a true v-fma, ;
\ Convert the reduced radian remainder to cycles; hardware supports full range.
\ Do not FRACT here: that loses phase and differs at wrap boundaries.
: rdna-sin, ( dst a work -- )
   {: target a work :}
   target a work rdna-wrap-radians,
   work $3e22f983 v-literal, target target work rdna-fmul,
   target target 256 + 53 vop1, ;
\ Same shared reduction for cosine; inputs and scratch contract match sine.
: rdna-cos, ( dst a work -- )
   {: target a work :}
   target a work rdna-wrap-radians,
   work $3e22f983 v-literal, target target work rdna-fmul,
   target target 256 + 54 vop1, ;

\ Materialize the current wave32 predicate mask as float32 zero/one per lane.
\ MOV and CNDMASK do not change VCC, so dst may alias a completed CMP input.
: rdna-bool, ( dst -- )
   dup 242 v-mov, dup 128 rot 1 vop2, ;
\ Emit a float comparison, then consume its VCC mask as a numeric result.
\ Inputs can alias dst, since both are read before rdna-bool, writes it.
\ predicate is an ISA VOPC opcode; frontends should use the named helpers.
: rdna-compare, ( dst a b predicate -- )
   >r swap vgpr? 256 + swap r> vopc, rdna-bool, ;
\ Ordered less-than: false if either operand is NaN. Both zeros compare equal.
: rdna-flt, ( dst a b -- ) 17 rdna-compare, ;
\ Ordered equality: NaN is unequal to itself; +0 and -0 are equal.
: rdna-feq, ( dst a b -- ) 18 rdna-compare, ;
\ Ordered less-or-equal, suitable for a numeric <= language binding.
: rdna-fle, ( dst a b -- ) 19 rdna-compare, ;
\ Ordered greater-than; operand order matches the language stack (a b >).
: rdna-fgt, ( dst a b -- ) 20 rdna-compare, ;
\ Ordered greater-or-equal; unordered inputs produce false.
: rdna-fge, ( dst a b -- ) 22 rdna-compare, ;
\ NEQ includes unordered inputs: NaN != anything is true, as in GLSL.
: rdna-fne, ( dst a b -- ) 29 rdna-compare, ;
\ Normalize one numeric value: nonzero (including NaN/infinity) becomes 1.0.
: rdna-truth, ( dst a -- ) 128 swap 29 vopc, rdna-bool, ;
\ Logical negation tests equality with zero, rather than complementing bits.
: rdna-not, ( dst a -- ) 128 swap 18 vopc, rdna-bool, ;

\ Truth is nonzero, not float-bitwise AND/OR. Normalize both operands.
\ Both operands are evaluated; these helpers do not implement short-circuiting.
\ Combining 0/1 with min/max. A NaN operand is nonzero; both signed zeros are false.
: rdna-and, ( dst a b work -- )
   {: target a b work :}
   work a rdna-truth, target b rdna-truth,
   target work 256 + target 15 vop2, ;
: rdna-or, ( dst a b work -- )
   {: target a b work :}
   work a rdna-truth, target b rdna-truth,
   target work 256 + target 16 vop2, ;

\ GLSL floor-based remainder for finite normal operands and nonzero divisor.
\ Refine a/b before FLOOR: plain reciprocal*multiply can fall below an exact
\ integer quotient and return a whole divisor instead of zero at boundaries.
\ q=a*r; residual=fma(-q,b,a); q=fma(residual,r,q).
\ Zero divisors, nonfinite inputs, overflow and subnormals need separate policy;
\ this sequence does not claim a complete IEEE division implementation.
: rdna-mod, ( dst a b reciprocal residual -- )
   {: target a b reciprocal residual :}
   reciprocal b vgpr? 256 + 42 vop1,
   target a reciprocal rdna-fmul,
   residual target b a true v-fma,
   target residual reciprocal target false v-fma,
   target target rdna-floor,
   target target b rdna-fmul,
   target a target rdna-fsub, ;

\ Hardware base-2 exponential. Input is an exponent, not a radian value.
: rdna-exp2, ( dst a -- ) vgpr? 256 + 37 vop1, ;
\ Hardware base-2 logarithm. Negative inputs produce NaN; zero produces -INF.
: rdna-log2, ( dst a -- ) vgpr? 256 + 39 vop1, ;
\ Natural exponential: exp(x) = exp2(x * log2(e)); work holds log2(e).
: rdna-exp, ( dst a work -- )
   {: target a work :}
   work $3fb8aa3b v-literal, target a work rdna-fmul,
   target target rdna-exp2, ;
\ Natural logarithm: ln(x) = log2(x) * ln(2). No implicit absolute value.
: rdna-log, ( dst a work -- )
   {: target a work :}
   target a rdna-log2, work $3f317218 v-literal,
   target target work rdna-fmul, ;
\ Positive-base power using exp2(y*log2(x)). Exceptional/negative bases and
\ 0^0 are not repaired here; language frontends choose their domain policy.
: rdna-pow, ( dst a b -- )
   {: target a b :}
   target a rdna-log2, target target b rdna-fmul,
   target target rdna-exp2, ;
\ Tangent shares the fused radian reduction with sin/cos and uses reciprocal division.
\ Accuracy degrades near odd multiples of pi/2, where tangent has poles.
: rdna-tan, ( dst a work cosine -- )
   {: target a work cosine :}
   target a work rdna-sin, cosine a work rdna-cos,
   target target cosine work rdna-fdiv, ;

\ atan2(y,x), with five scratch VGPRs, preserves both input registers.
\ Reduce to r=min(abs(x),abs(y))/max(...), then q=r/(1+sqrt(1+r*r)).
\ q <= sqrt(2)-1; the odd Taylor polynomial through q^17 converges rapidly.
\ Quadrant reconstruction uses CNDMASK, without changing EXEC or branching.
\ Tiny/subnormal ratios remain subject to the kernel's float-denormal mode.
: rdna-atan2, ( dst y x ax ay r work z -- )
   {: target y x ax ay r work z :}
   ax x rdna-fabs, ay y rdna-fabs,
   r ax 256 + ay 15 vop2, work ax 256 + ay 16 vop2,
   work work 256 + 42 vop1, r r work rdna-fmul,
   \ atan2(0,0): choose r=0; both infinite magnitudes: choose r=1.
   ax ax 256 + ay 16 vop2, 128 ax 18 vopc,
   work 0 v-literal, r r 256 + work 1 vop2,
   work $7f800000 v-literal, ax x rdna-fabs,
   ax ax 256 + ay 15 vop2,
   ax 256 + work 18 vopc, work $3f800000 v-literal,
   r r 256 + work 1 vop2,
   work r r rdna-fmul, work 242 work 3 vop2,
   work work rdna-sqrt, work 242 work 3 vop2,
   work work 256 + 42 vop1, target r work rdna-fmul,
   z target target rdna-fmul,
   \ Horner coefficients 1/17, -1/15, ... -1/3, 1, all float32.
   r $3d70f0f1 v-literal,
   work $bd888889 v-literal, r r z work false v-fma,
   work $3d9d89d9 v-literal, r r z work false v-fma,
   work $bdba2e8c v-literal, r r z work false v-fma,
   work $3de38e39 v-literal, r r z work false v-fma,
   work $be124925 v-literal, r r z work false v-fma,
   work $3e4ccccd v-literal, r r z work false v-fma,
   work $beaaaaab v-literal, r r z work false v-fma,
   work $3f800000 v-literal, r r z work false v-fma,
   target target r rdna-fmul, target 244 target 8 vop2,
   \ If |y|>|x| use pi/2-angle; then handle the sign bit of x (incl -0).
   work $3fc90fdb v-literal, work work target rdna-fsub,
   ax x rdna-fabs, ay y rdna-fabs, ax 256 + ay 17 vopc,
   target target 256 + work 1 vop2,
   work $40490fdb v-literal, work work target rdna-fsub,
   \ Compare x-bits < 0 as a signed integer to include negative zero.
   ax 0 v-literal, x 256 + ax 65 vopc,
   target target 256 + work 1 vop2,
   \ Copy y's sign, preserving signed-zero results on the positive x axis.
   ay 255 y 27 vop2, $80000000 d,
   target target 256 + ay 29 vop2,
   \ Propagate NaNs after min/max and quadrant operations have completed.
   work y x rdna-fadd, y 256 + x 24 vopc,
   target target 256 + work 1 vop2, ;
\ Unary atan is atan2(x,1); the sixth scratch holds that constant input.
: rdna-atan, ( dst a w0 w1 w2 w3 w4 one -- )
   {: target a w0 w1 w2 w3 w4 one :}
   one $3f800000 v-literal,
   target a one w0 w1 w2 w3 w4 rdna-atan2, ;

\ Per-lane numeric select. Any nonzero condition chooses true-value.
: rdna-select, ( dst condition false-value true-value -- )
   {: target condition no yes :}
   128 condition 29 vopc, target no 256 + yes 1 vop2, ;
end-package
