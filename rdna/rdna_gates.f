\ Firth port of rdna35/rdna_gates.f.
\ Register-level stable gates shared by neural and recurrent compilers.
\ Plain VGPR indices; all scratch registers must be distinct from input/output.
\ Input may equal output. VCC is clobbered; no memory, allocation or model policy.
\ rdna-gates helper: gate sigmoid,.
: gate-sigmoid,
    {: | l-dst l-input l-t l-reciprocal l-work :}
    ( dst input t reciprocal work -- )
    to l-work to l-reciprocal to l-t to l-input to l-dst
    l-t l-input rdna-fabs, l-t l-t rdna-fnegate, l-t l-t l-work rdna-exp,
    l-reciprocal 242 l-t 3 vop2, l-reciprocal l-reciprocal 256 + 42 vop1,
    l-t l-t l-reciprocal rdna-fmul,
    l-input 256 + 128 17 vopc, l-dst l-reciprocal 256 + l-t 1 vop2, ;

\ rdna-gates helper: gate softplus,.
: gate-softplus,
    {: | l-dst l-input l-t l-magnitude l-logarithm l-polynomial l-coefficient :}
    ( dst input t magnitude logarithm polynomial coefficient -- )
    to l-coefficient to l-polynomial to l-logarithm to l-magnitude to l-t to l-input to l-dst
    l-magnitude l-input rdna-fabs, l-t l-magnitude rdna-fnegate, l-t l-t l-coefficient rdna-exp,
    l-logarithm 242 l-t 3 vop2, l-logarithm l-logarithm l-coefficient rdna-log,
    \ log1p's degree-eight series avoids cancellation for t<exp(-2).
    l-polynomial $be000000 v-literal,
    l-coefficient $3e124925 v-literal, l-polynomial l-polynomial l-t l-coefficient false v-fma,
    l-coefficient $be2aaaab v-literal, l-polynomial l-polynomial l-t l-coefficient false v-fma,
    l-coefficient $3e4ccccd v-literal, l-polynomial l-polynomial l-t l-coefficient false v-fma,
    l-coefficient $be800000 v-literal, l-polynomial l-polynomial l-t l-coefficient false v-fma,
    l-coefficient $3eaaaaab v-literal, l-polynomial l-polynomial l-t l-coefficient false v-fma,
    l-coefficient 241 v-mov, l-polynomial l-polynomial l-t l-coefficient false v-fma,
    l-coefficient 242 v-mov, l-polynomial l-polynomial l-t l-coefficient false v-fma,
    l-polynomial l-polynomial l-t rdna-fmul,
    l-coefficient 244 v-mov, l-magnitude 256 + l-coefficient 20 vopc,
    l-t l-logarithm 256 + l-polynomial 1 vop2,
    l-dst 128 l-input 16 vop2, l-dst l-dst l-t rdna-fadd, ;

