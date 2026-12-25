\ Haiku float-stack backend. Same source files as ../haiku, native RDNA output.
\ Configurable row-major compute canvas, four float32 components per pixel.
package native-haiku
public
\ Explicit legacy compatibility only; strict compilation is the default.
variable native-permissive variable unknown-count variable stub-count
\ Set dimensions before compilation; 256x256 preserves the original ABI/code.
variable native-width 256 native-width !
variable native-height 256 native-height !
\ Final-code boundaries for native diagnostics; offsets are byte counts.
variable native-prologue-bytes variable native-term-bytes
private
variable float-bits
: need ( n -- )
   sp @ - dup 0> 0= if drop exit then
   native-permissive @ 0= s" kernel stack underflow" ?err
   reg-new dup 0 v-literal, {: missing zero :}
   sp @ missing + model-limit @ > s" kernel stack overflow" ?err
   model model missing cells + sp @ cells move
   missing 0 ?do zero model i cells + ! loop missing sp +! ;
: float-literal, ( F: r -- ) float-bits sf! float-bits l@ literal, ;
: divide, ['] rdna-fdiv, lower-binary-work ;
: sin, ['] rdna-sin, lower-unary-work ;
: cos, ['] rdna-cos, lower-unary-work ;
: negate, ['] rdna-fnegate, lower-unary ;
: absolute, ['] rdna-fabs, lower-unary ;
\ Salon's sqrt deliberately applies abs first; the reusable hardware sqrt does not.
: salon-sqrt, absolute, ['] rdna-sqrt, lower-unary ;
\ Salon chooses abs domains; keep that policy out of the reusable math library.
: salon-log, absolute, ['] rdna-log, lower-unary-work ;
: salon-pow, ( dst a b work -- )
   {: target a b work :} work a rdna-fabs, target work b rdna-pow, ;
: normalize, 0e float-literal, 16 alu-binary 1e float-literal, 15 alu-binary ;
: input-prologue,
   $84048502 d,                         \ s4 = incoming workgroup ID * 32
   s-load-output,
   $f4000140 d, $f8000008 d,            \ s5 = time at kernarg+8
   wait-scalar,
   1 4 0 37 vop2,
   state-used @ if
      2 134 1 24 vop2, 6 133 1 24 vop2, 2 258 6 37 vop2,
   else 2 132 1 24 vop2, then     \ gid and gid*16 byte output offset
   native-width @ 256 = native-height @ 256 = and if
   6 255 v-literal,
   3 257 6 27 vop2,                    \ x index = gid & 255
   4 136 1 25 vop2,                    \ y index = gid >> 8
   3 259 6 vop1, 4 260 6 vop1,        \ uint32 -> float32
   6 $3f000000 v-literal,               \ pixel centers, +0.5
   3 259 6 3 vop2, 4 260 6 3 vop2,
   6 $3b800000 v-literal,               \ divide by 256
   3 259 6 8 vop2, 4 260 6 8 vop2,
   else
      \ Split linear ID with a float quotient estimate, then correct either
      \ adjacent row. Remainder arithmetic is exact for the bounded pixel grid.
      \ This avoids reciprocal rounding moving the last pixel into the next row.
      \ v0/v6/v7 are prologue scratch; only x=v3, y=v4 survive into the body.
      3 257 6 vop1,
      1e native-width @ s>f f/ float-bits sf! 6 float-bits l@ v-literal,
      4 3 6 rdna-fmul, 4 4 rdna-floor,
      native-width @ s>f float-bits sf! 7 float-bits l@ v-literal,
      6 4 7 rdna-fmul, 3 3 6 rdna-fsub,
      6 242 v-mov,                    \ float32 one
      128 3 20 vopc,                 \ remainder < 0: quotient was one too high
      0 4 6 rdna-fsub, 4 260 0 1 vop2,
      0 3 7 rdna-fadd, 3 259 0 1 vop2,
      263 3 19 vopc,                 \ width <= remainder: one too low
      0 4 6 rdna-fadd, 4 260 0 1 vop2,
      0 3 7 rdna-fsub, 3 259 0 1 vop2,
      6 $3f000000 v-literal,
      3 3 6 rdna-fadd, 4 4 6 rdna-fadd,
      1e native-width @ s>f f/ float-bits sf! 6 float-bits l@ v-literal,
      \ Refine pixel-center division so exact fractions (e.g. the center
      \ column at x=0.5) do not drift across FLOOR/comparison boundaries.
      0 3 6 rdna-fmul, 3 0 7 3 true v-fma, 3 3 6 0 false v-fma,
      1e native-height @ s>f f/ float-bits sf! 6 float-bits l@ v-literal,
      native-height @ s>f float-bits sf! 7 float-bits l@ v-literal,
      0 4 6 rdna-fmul, 4 0 7 4 true v-fma, 4 4 6 0 false v-fma,
   then
   5 5 v-mov, ;                        \ persistent time input
: component-slot ( index -- address ) cells model + ;
: finish-haiku,
   sp @ 4 > if
      native-permissive @ 0= s" haiku leaves more than RGBA" ?err
      begin sp @ 4 > while pop drop repeat
   then
   begin sp @ 3 < while 0e float-literal, repeat
   sp @ 3 = if 1e float-literal, then
   \ Keep all components live in the model while normalizing/replacing slots.
   4 0 do i component-slot @ push normalize, pop i component-slot ! loop
   3 0 do i component-slot @ push 3 component-slot @ push
      8 alu-binary pop i component-slot ! loop
   4 0 do $dc6a0000 i 4 * or d,
      i component-slot @ 8 lshift $00020002 or d,
   loop wait-stores, endpgm, ;

: h2dup
   sp @ 2 < s" kernel stack underflow" ?err
   model sp @ 2 - cells + @ push model sp @ 2 - cells + @ push ;
\ Pure model permutations: no GPU move instructions are needed.
: hrot
   sp @ 3 < s" kernel stack underflow" ?err
   pop pop pop {: c b a :} b push c push a push ;
: h-rot
   sp @ 3 < s" kernel stack underflow" ?err
   pop pop pop {: c b a :} c push a push b push ;

\ Uniform loads are scalar; each materialized value gets a fresh model VGPR.
: uniform, ( byte-offset -- )
   5 0 rot s-load-b32, wait-scalar, reg-new dup 5 v-mov, push ;
: memory-load, ( dst index address work -- )
   {: target index address work :}
   true state-used ! address index work state-address,
   target address 16 state-load, ;
: memory-store, ( value index address work -- )
   {: value index address work :}
   true state-used ! address index work state-address,
   value address 16 state-store, ;
: random,
   true state-used ! 4 reserve-work
   lower-work @ 2 80 state-load,
   lower-work cell+ @ lower-work @ 5 3 4
   lower-work 2 cells + @ lower-work 3 cells + @ rdna-random,
   lower-work cell+ @ 2 80 state-store,
   4 release-work lower-work cell+ @ push ;
: button-bit, ( dst b bit limit buttons reciprocal residual -- )
   {: target b bit limit buttons reciprocal residual :}
   bit b rdna-floor, bit bit rdna-exp2,
   limit 244 bit 8 vop2,
   5 0 24 s-load-b32, wait-scalar, buttons 5 v-mov,
   target buttons limit reciprocal residual rdna-mod,
   target target bit rdna-fge, ;
: value-return,
   return-depth @ 0= native-permissive @ and if 0 literal, else rpop push then ;
: value-return@,
   return-depth @ 0= native-permissive @ and if 0 literal, else rpeek push then ;

wordlist constant haiku-words
get-current haiku-words set-current
: x 3 push ;
: y 4 push ;
: t 5 push ;
: dt 12 uniform, ;
: mx 16 uniform, ;
: my 20 uniform, ;
: buttons 24 uniform, ;
: button 1 need 5 ['] button-bit, lower-unary-works ;
: pi 3.141592653589793e float-literal, ;
: + 2 need 3 alu-binary ;
: - 2 need 4 alu-binary ;
: * 2 need 8 alu-binary ;
: / 2 need divide, ;
: sin 1 need sin, ;
: cos 1 need cos, ;
: tan 1 need 2 ['] rdna-tan, lower-unary-works ;
: exp 1 need ['] rdna-exp, lower-unary-work ;
: log 1 need salon-log, ;
: atan2 2 need 5 ['] rdna-atan2, lower-binary-works ;
: pow 2 need ['] salon-pow, lower-binary-work ;
: ** 2 need ['] salon-pow, lower-binary-work ;
: abs 1 need absolute, ;
: negate 1 need negate, ;
: floor 1 need 36 unary ;
: ceil 1 need ['] rdna-ceil, lower-unary ;
: fract 1 need 32 unary ;
: sqrt 1 need salon-sqrt, ;
: min 2 need 15 alu-binary ;
: max 2 need 16 alu-binary ;
: = 2 need ['] rdna-feq, lower-binary ;
: <> 2 need ['] rdna-fne, lower-binary ;
: < 2 need ['] rdna-flt, lower-binary ;
: <= 2 need ['] rdna-fle, lower-binary ;
: > 2 need ['] rdna-fgt, lower-binary ;
: >= 2 need ['] rdna-fge, lower-binary ;
: and 2 need ['] rdna-and, lower-binary-work ;
: or 2 need ['] rdna-or, lower-binary-work ;
: not 1 need ['] rdna-not, lower-unary ;
: mod 2 need ['] rdna-mod, lower-binary-work2 ;
\ Complex stack order: ( ar ai br bi -- real imag ).
: z+ 4 need 0 ['] rdna-cadd, lower-pair-binary ;
: z* 4 need 1 ['] rdna-cmul, lower-pair-binary ;
: dup 1 need peek push ;
: drop 1 need pop drop ;
: swap 2 need pop >r pop r> push push ;
: over 2 need pop >r peek r> push push ;
: 2dup 2 need h2dup ;
: rot 3 need hrot ;
: -rot 3 need h-rot ;
: >r 1 need pop rpush ;
: r> value-return, ;
: r@ value-return@, ;
: push 1 need pop rpush ;
: pop value-return, ;
: if 1 need branch-if ;
: else branch-else ;
: then branch-then ;
: @ 1 need 2 ['] memory-load, lower-unary-works ;
: ! 2 need 2 ['] memory-store, lower-binary-effect ;
: random random, ;
\ Match the existing GLSL media stubs explicitly; these are not texture/audio IO.
: sample 2 need 1 stub-count +! pop drop pop drop 0e float-literal, 0.9e float-literal, 0.7e float-literal, ;
: bwsample 2 need 1 stub-count +! pop drop pop drop 0.608e float-literal, ;
: audio 1 need 1 stub-count +! pop drop ;

set-current
\ Resolve a token without emitting code, so definition bodies can capture
\ primitive execution tokens and literal bits at their original binding time.
: resolve-haiku-token ( a u -- parameter action-xt )
   2dup haiku-words search-wordlist if >r 2drop r> ['] execute exit then
   2dup >float if 2drop float-bits sf! float-bits l@ ['] literal, exit then
   native-permissive @ if
      2drop 1 unknown-count +! 0 ['] literal, exit
   then
   ." unsupported native haiku word: " type cr -201 throw ;
create body-code code-capacity allot
variable body-size
public
: native-vgpr-count ( -- n ) max-register @ 7 max 7 + 8 / 8 * ;
: native-output-stride ( -- n ) state-used @ if 96 else 16 then ;
: compile-native-haiku ( a u -- )
   native-width @ 1 16385 within native-height @ 1 16385 within and 0=
   s" invalid native dimensions" ?err
   native-width @ native-height @ * 11184800 > s" native canvas too large" ?err
   reset-stacks reset-control state-reset 0 unknown-count ! 0 stub-count !
   native-permissive @ if 256 register-limit ! 256 model-limit !
   else 64 register-limit ! 64 model-limit ! then
   6 first-temp ! reset-code
   native-permissive @ language-permissive !
   ['] resolve-haiku-token compile-shader-language finish-control
   code-size @ native-term-bytes ! finish-haiku,
   code@ dup body-size ! body-code swap move
   reset-code input-prologue, state-used @ if initialize-state, then
   code-size @ native-prologue-bytes !
   body-code body-size @ append-code ;
end-package
