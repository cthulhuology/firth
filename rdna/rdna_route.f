\ Firth port of rdna35/rdna_route.f.
\ Serial host top-k router. FP32 logits/probabilities, host-cell IDs, FP32 weights.
\ Ties follow the pinned CPU comparator-only introsort. No GPU/FFI dependency.
\ Storage for maximum.
fvariable rdna-route/maximum

\ Discard process-local runtime state in saved images.
rdna-route/maximum cell volatile

\ Storage for total.
fvariable rdna-route/total

\ Discard process-local runtime state in saved images.
rdna-route/total cell volatile

\ Storage for best.
fvariable rdna-route/best

\ Discard process-local runtime state in saved images.
rdna-route/best cell volatile

\ Storage for normalization.
fvariable rdna-route/normalization

\ Discard process-local runtime state in saved images.
rdna-route/normalization cell volatile

\ Storage for rounded.
create rdna-route/rounded 4 allot
rdna-route/rounded here over - volatile

\ Storage for routing scratch.
create rdna-route/routing-scratch 65536 2 cells * allot
rdna-route/routing-scratch here over - volatile

\ rdna-route helper: f32.
: rdna-route/f32
    rdna-route/rounded sf! rdna-route/rounded sf@ ;

\ Optional CPU-only observer: 0 begin,1 successful completion.
\ Configurable route profile operation.
defer route-profile

['] rdna-ignore-two is route-profile

\ rdna-route helper: route select.
: route-select
    {: | l-logits l-experts l-selected l-ids l-weights l-probabilities l-order :}
    ( logits experts selected ids weights -- )
    to l-weights to l-ids to l-selected to l-experts to l-logits 0 to l-probabilities 0 to l-order
    0 0 route-profile
    l-experts 1 65537 within l-selected 1 l-experts 1+ within and 0= s" invalid routing dimensions" ?err
    l-logits 0> l-ids 0> and l-weights 0> and 0= s" invalid router pointers" ?err
    l-ids l-weights l-selected 4 * + u< l-weights l-ids l-selected cells + u< and s" router outputs overlap" ?err
    l-experts 0 do l-logits i 4 * + u32-field@ $7f800000 and $7f800000 = s" nonfinite routing logit" ?err loop
    rdna-route/routing-scratch to l-probabilities
    l-probabilities l-experts cells + to l-order
    l-logits sf@ rdna-route/maximum f! l-experts 0 do l-logits i 4 * + sf@ rdna-route/maximum f@ fmax rdna-route/maximum f! loop
    0e0 rdna-route/total f! l-experts 0 do l-logits i 4 * + sf@ rdna-route/maximum f@ f- rdna-route/f32 fexp rdna-route/f32
    fdup l-probabilities i 4 * + sf! rdna-route/total f@ f+ rdna-route/total f! loop
    rdna-route/total f@ rdna-route/f32 rdna-route/total f! l-experts 0 do l-probabilities i 4 * + dup sf@ rdna-route/total f@ f/ sf! loop
    l-experts 0 do i l-order i cells + ! loop l-order l-experts l-probabilities rdna-route/reference-sort
    0e0 rdna-route/normalization f! l-selected 0 do
    l-order i cells + @ dup l-ids i cells + ! 4 * l-probabilities + sf@
    fdup l-weights i 4 * + sf! rdna-route/normalization f@ f+ rdna-route/normalization f!
    loop
    rdna-route/normalization f@ rdna-route/f32 6.103515625e-5 fmax rdna-route/normalization f!
    l-selected 0 do l-weights i 4 * + dup sf@ rdna-route/normalization f@ f/ sf! loop 1 0 route-profile ;

