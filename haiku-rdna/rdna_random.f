\ Salon-compatible deterministic hash step. No allocator, runtime or buffer ABI.
\ All inputs/outputs/scratch are distinct plain VGPR indices; inputs preserved.
\ Uses the reusable float32 mod/trig helpers, so expression fusion differences
\ from GLSL can be amplified by the final FRACT. This is not a statistical RNG.
package rdna-random
public
: rdna-random, ( dst seed time x y c term -- )
   {: target seed time x y c term :}
   c $3727c462 v-literal, \ float32 reciprocal of 100003
   target time c rdna-fmul, target target rdna-floor,
   c $47c35180 v-literal, target target c time true v-fma,
   c $47cb3a80 v-literal, \ 104053
   target c seed target false v-fma,
   c $47c6f680 v-literal, \ 101869
   term x c rdna-fmul, target target term rdna-fadd,
   c $47c84280 v-literal, \ 102533
   term y c rdna-fmul, target target term rdna-fadd,
   term target 256 + v-mov, target term c rdna-sin,
   c $47ca9580 v-literal, \ 103723
   target target c rdna-fmul, target target rdna-fract, ;
end-package
