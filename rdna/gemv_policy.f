\ Firth port of rdna35/gemv_policy.f.
\ Shared GEMV code-generation policy, independent of model family.
\ gemv load reference.
0 constant gemv-load-reference

\ gemv load overlapped.
1 constant gemv-load-overlapped

\ gemv load auto.
2 constant gemv-load-auto

\ Storage for gemv load policy.
variable gemv-load-policy

2 gemv-load-policy !

\ rdna-gemv-policy helper: gemv load policy!.
: gemv-load-policy!
    ( policy -- )
    dup 0 3 within 0= s" unsupported GEMV load policy" ?err gemv-load-policy ! ;

\ rdna-gemv-policy helper: gemv load policy@.
: gemv-load-policy@
    ( -- policy ) gemv-load-policy @ ;

\ Convenience override for paired reference/overlap tests.
\ rdna-gemv-policy helper: gemv load overlap!.
: gemv-load-overlap!
    ( flag -- ) if 1 else 0 then gemv-load-policy! ;

\ rdna-gemv-policy helper: gemv load overlap?.
: gemv-load-overlap?
    ( -- flag ) gemv-load-policy@ 0<> ;

\ gemv overlap min trips.
\ Auto keeps serial loads for K<=1024; no change to accumulation order.
32 constant gemv-overlap-min-trips

\ Known descriptors resolve on the host, avoiding the generic GPU branch.
\ rdna-gemv-policy helper: gemv policy for shape.
: gemv-policy-for-shape
    {: | l-columns l-rows :}
    ( K M -- policy )
    to l-rows to l-columns gemv-load-policy@ dup gemv-load-auto <> if exit then drop
    l-columns 1024 > if 1 else 0 then ;

