\ Firth port of rdna35/rdna_moe_batch.f.
\ Retained cross-token MoE dispatch. Route/rank slots keep scalar reduction order.
\ Create before sealed execution; caller retains input/output until close.
\ magic.
$4d424131 constant rdna-moe-batch/magic

\ token limit.
16 constant rdna-moe-batch/token-limit

\ view base.
19 constant rdna-moe-batch/view-base

\ owner.
rdna-moe-batch/view-base rdna-moe-batch/token-limit 4 * + cells constant rdna-moe-batch//owner

\ rdna-moe-batch helper: field.
: rdna-moe-batch/field
    cells + ;

\ rdna-moe-batch helper: checked.
: rdna-moe-batch/checked
    dup @ rdna-moe-batch/magic <> s" invalid batched MoE owner" ?err ;

\ rdna-moe-batch helper: h.
: rdna-moe-batch/h
    ( owner slot -- handle ) rdna-moe-batch/field @ ;

\ rdna-moe-batch helper: view cell.
: rdna-moe-batch/view-cell
    ( owner token kind -- address ) swap 4 * + rdna-moe-batch/view-base + rdna-moe-batch/field ;

\ rdna-moe-batch helper: total.
: rdna-moe-batch/total
    5 rdna-moe-batch/h ;

\ rdna-moe-batch helper: hidden.
: rdna-moe-batch/hidden
    1 rdna-moe-batch/h ;

\ rdna-moe-batch helper: rows.
: rdna-moe-batch/rows
    2 rdna-moe-batch/h ;

\ rdna-moe-batch helper: used.
: rdna-moe-batch/used
    3 rdna-moe-batch/h ;

\ rdna-moe-batch helper: capacity.
: rdna-moe-batch/capacity
    4 rdna-moe-batch/h ;

\ rdna-moe-batch helper: aview.
: rdna-moe-batch/aview
    0 rdna-moe-batch/view-cell @ ;

\ rdna-moe-batch helper: wview.
: rdna-moe-batch/wview
    1 rdna-moe-batch/view-cell @ ;

\ rdna-moe-batch helper: oview.
: rdna-moe-batch/oview
    2 rdna-moe-batch/view-cell @ ;

\ rdna-moe-batch helper: xview.
: rdna-moe-batch/xview
    3 rdna-moe-batch/view-cell @ ;

\ rdna-moe-batch helper: cleanup.
: rdna-moe-batch/cleanup
    {: | l-owner :}
    to l-owner l-owner rdna-moe-batch/capacity 0 ?do 4 0 do l-owner j i rdna-moe-batch/view-cell dup @ ?dup if gpu-free-base then 0 swap ! loop loop
    l-owner 18 rdna-moe-batch/field dup @ ?dup if gpu-free-base then 0 swap !
    l-owner 9 rdna-moe-batch/field dup @ ?dup if gpu-free-base then 0 swap !
    18 8 do l-owner i rdna-moe-batch/field dup @ ?dup if gpu-free-base then 0 swap ! loop ;

\ rdna-moe-batch helper: allocate buffers.
: rdna-moe-batch/allocate-buffers
    {: | l-owner l-bytes :}
    to l-owner 0 to l-bytes
    l-owner rdna-moe-batch/capacity l-owner rdna-moe-batch/used * l-owner rdna-moe-batch/rows * 4 tensor-byte-product to l-bytes
    l-bytes 2* gpu-buffer-base l-owner 8 rdna-moe-batch/field !
    l-owner 8 rdna-moe-batch/h l-bytes l-bytes gpu-view-base l-owner 9 rdna-moe-batch/field !
    l-bytes gpu-buffer-base l-owner 10 rdna-moe-batch/field !
    l-owner rdna-moe-batch/capacity l-owner rdna-moe-batch/total * l-owner rdna-moe-batch/hidden * 4 tensor-byte-product gpu-buffer-base l-owner 11 rdna-moe-batch/field !
    l-owner rdna-moe-batch/capacity l-owner rdna-moe-batch/total * 4 tensor-byte-product gpu-buffer-base l-owner 12 rdna-moe-batch/field !
    l-owner rdna-moe-batch/capacity l-owner rdna-moe-batch/used * 64 tensor-byte-product gpu-buffer-base l-owner 13 rdna-moe-batch/field !
    l-owner rdna-moe-batch/total l-owner rdna-moe-batch/used > if
    l-owner rdna-moe-batch/capacity l-owner rdna-moe-batch/rows * 4 tensor-byte-product to l-bytes
    17 14 do l-bytes gpu-buffer-base l-owner i rdna-moe-batch/field ! loop
    l-owner rdna-moe-batch/capacity 4 * gpu-buffer-base l-owner 17 rdna-moe-batch/field !
    l-owner 11 rdna-moe-batch/h l-owner rdna-moe-batch/used l-owner rdna-moe-batch/hidden * 4 *
    l-owner rdna-moe-batch/capacity l-owner rdna-moe-batch/total * l-owner rdna-moe-batch/used - l-owner rdna-moe-batch/hidden * 4 * gpu-view-base l-owner 18 rdna-moe-batch/field !
    then
    l-owner rdna-moe-batch/capacity 0 do
    l-owner 11 rdna-moe-batch/h i l-owner rdna-moe-batch/total * l-owner rdna-moe-batch/hidden * 4 * l-owner rdna-moe-batch/total l-owner rdna-moe-batch/hidden * 4 * gpu-view-base l-owner i 0 rdna-moe-batch/view-cell !
    l-owner 12 rdna-moe-batch/h i l-owner rdna-moe-batch/total * 4 * l-owner rdna-moe-batch/total 4 * gpu-view-base l-owner i 1 rdna-moe-batch/view-cell !
    l-owner 7 rdna-moe-batch/h i l-owner rdna-moe-batch/hidden * 4 * l-owner rdna-moe-batch/hidden 4 * gpu-view-base l-owner i 2 rdna-moe-batch/view-cell !
    l-owner 6 rdna-moe-batch/h i l-owner rdna-moe-batch/hidden * 4 * l-owner rdna-moe-batch/hidden 4 * gpu-view-base l-owner i 3 rdna-moe-batch/view-cell !
    loop ;

\ rdna-moe-batch helper: matrix?.
: rdna-moe-batch/matrix?
    {: | l-tensor l-rank l-k l-m l-set :}
    ( tensor expert-rank K M set -- )
    to l-set to l-m to l-k to l-rank to l-tensor l-tensor l-rank l-set gguf-rank?
    l-tensor 0 l-set gguf-set-ne l-k <> l-tensor 1 l-set gguf-set-ne l-m <> or s" batched expert matrix geometry" ?err ;

\ rdna-moe-batch helper: preflight.
: rdna-moe-batch/preflight
    {: | l-set l-gate l-up l-down l-ids l-weights l-shared l-n l-owner l-experts :}
    ( set gate up down ids probabilities shared n owner -- )
    to l-owner to l-n to l-shared to l-weights to l-ids to l-down to l-up to l-gate to l-set 0 to l-experts l-owner rdna-moe-batch/checked drop
    l-set gguf-set-resident? 0= s" batched experts require resident weights" ?err
    l-n 1 l-owner rdna-moe-batch/capacity 1+ within 0= s" batched expert token count" ?err
    l-ids 0> l-weights 0> and 0= s" invalid batched route pointers" ?err
    l-owner 6 rdna-moe-batch/h l-n l-owner rdna-moe-batch/hidden * 4 tensor-byte-product false tensor-buffer-check
    l-owner 7 rdna-moe-batch/h l-n l-owner rdna-moe-batch/hidden * 4 tensor-byte-product true tensor-buffer-check
    l-owner 6 rdna-moe-batch/h l-owner 7 rdna-moe-batch/h tensor-disjoint
    l-gate 3 l-owner rdna-moe-batch/hidden l-owner rdna-moe-batch/rows l-set rdna-moe-batch/matrix? l-up 3 l-owner rdna-moe-batch/hidden l-owner rdna-moe-batch/rows l-set rdna-moe-batch/matrix?
    l-down 3 l-owner rdna-moe-batch/rows l-owner rdna-moe-batch/hidden l-set rdna-moe-batch/matrix? l-gate 2 l-set gguf-set-ne to l-experts
    l-up 2 l-set gguf-set-ne l-experts <> l-down 2 l-set gguf-set-ne l-experts <> or s" batched expert count mismatch" ?err
    l-n l-owner rdna-moe-batch/used * 0 do l-ids i cells + @ 0 l-experts within 0= s" batched route ID out of range" ?err
    l-weights i 4 * + u32-field@ dup $80000000 and swap $7f800000 and $7f800000 = or s" invalid batched route weight" ?err loop
    l-shared if l-owner rdna-moe-batch/total l-owner rdna-moe-batch/used = s" batched shared storage unavailable" ?err
    l-shared @ 2 l-owner rdna-moe-batch/hidden l-owner rdna-moe-batch/rows l-set rdna-moe-batch/matrix? l-shared cell+ @ 2 l-owner rdna-moe-batch/hidden l-owner rdna-moe-batch/rows l-set rdna-moe-batch/matrix?
    l-shared 2 cells + @ 2 l-owner rdna-moe-batch/rows l-owner rdna-moe-batch/hidden l-set rdna-moe-batch/matrix?
    l-shared 3 cells + @ 0 l-set gguf-set-ne l-owner rdna-moe-batch/hidden <>
    l-shared 3 cells + @ 1 l-set gguf-set-ne 1 <> or s" batched shared router geometry" ?err then ;

\ Phase observer: (phase edge --), edge 0=begin,1=completed. Host durations
\ include descriptor validation, runtime calls and waits; never GPU timestamps.
\ 0=weights,1=routed gate/up,2=activation,3=routed down,4=shared,5=reduction.
\ 6/7 are descriptor-build subspans inside 1/3; do not add them twice.
\ Configurable moe batch profile operation.
defer moe-batch-profile

['] rdna-ignore-two is moe-batch-profile

\ rdna-moe-batch helper: route weights.
: rdna-moe-batch/route-weights
    {: | l-weights l-n l-owner :}
    ( weights n owner -- )
    to l-owner to l-n to l-weights l-n 0 do l-weights i l-owner rdna-moe-batch/used * 4 * + l-owner i rdna-moe-batch/wview gpu-host drop l-owner rdna-moe-batch/used 4 * move loop ;

\ rdna-moe-batch helper: gates.
: rdna-moe-batch/gates
    {: | l-set l-gate l-up l-ids l-n l-owner :}
    ( set gate up ids n owner -- )
    to l-owner to l-n to l-ids to l-up to l-gate to l-set
    6 0 moe-batch-profile
    l-owner rdna-moe-batch/hidden l-owner rdna-moe-batch/rows l-owner 13 rdna-moe-batch/h l-n l-owner rdna-moe-batch/used * 2* l-owner 6 rdna-moe-batch/h l-owner 8 rdna-moe-batch/h gguf-group-open-slots
    l-n 0 do l-owner rdna-moe-batch/used 0 do
    l-gate l-ids j l-owner rdna-moe-batch/used * i + cells + @ l-set l-owner 6 rdna-moe-batch/h j l-owner rdna-moe-batch/hidden * 4 *
    l-owner 8 rdna-moe-batch/h j l-owner rdna-moe-batch/used * i + l-owner rdna-moe-batch/rows * 4 * gguf-group-add
    l-up l-ids j l-owner rdna-moe-batch/used * i + cells + @ l-set l-owner 6 rdna-moe-batch/h j l-owner rdna-moe-batch/hidden * 4 *
    l-owner 9 rdna-moe-batch/h j l-owner rdna-moe-batch/used * i + l-owner rdna-moe-batch/rows * 4 * gguf-group-add
    loop loop 6 1 moe-batch-profile gguf-group-run ;

\ rdna-moe-batch helper: downs.
: rdna-moe-batch/downs
    {: | l-set l-down l-ids l-n l-owner :}
    ( set down ids n owner -- )
    to l-owner to l-n to l-ids to l-down to l-set
    7 0 moe-batch-profile
    l-owner rdna-moe-batch/rows l-owner rdna-moe-batch/hidden l-owner 13 rdna-moe-batch/h l-n l-owner rdna-moe-batch/used * l-owner 10 rdna-moe-batch/h l-owner 11 rdna-moe-batch/h gguf-group-open-slots
    l-n 0 do l-owner rdna-moe-batch/used 0 do
    l-down l-ids j l-owner rdna-moe-batch/used * i + cells + @ l-set l-owner 10 rdna-moe-batch/h j l-owner rdna-moe-batch/used * i + l-owner rdna-moe-batch/rows * 4 *
    l-owner 11 rdna-moe-batch/h j l-owner rdna-moe-batch/total * i + l-owner rdna-moe-batch/hidden * 4 * gguf-group-add
    loop loop 7 1 moe-batch-profile gguf-group-run ;

\ rdna-moe-batch helper: shared worker.
: rdna-moe-batch/shared-worker
    {: | l-set l-shared l-n l-owner :}
    ( set shared n owner -- )
    to l-owner to l-n to l-shared to l-set
    l-shared @ 0 l-set l-owner 6 rdna-moe-batch/h l-owner 14 rdna-moe-batch/h l-n gguf-product-batch
    l-shared cell+ @ 0 l-set l-owner 6 rdna-moe-batch/h l-owner 15 rdna-moe-batch/h l-n gguf-product-batch
    tensor-swiglu l-owner 14 rdna-moe-batch/h l-owner 15 rdna-moe-batch/h l-owner 16 rdna-moe-batch/h l-n l-owner rdna-moe-batch/rows * op-binary
    l-shared 2 cells + @ 0 l-set l-owner 16 rdna-moe-batch/h l-owner 18 rdna-moe-batch/h l-n l-owner rdna-moe-batch/rows 4 * l-owner rdna-moe-batch/total l-owner rdna-moe-batch/hidden * 4 * gguf-product-batch-strided
    l-shared 3 cells + @ 0 l-set l-owner 6 rdna-moe-batch/h l-owner 17 rdna-moe-batch/h l-n gguf-product-batch ;

\ rdna-moe-batch helper: shared run.
: rdna-moe-batch/shared-run
    {: | l-set l-shared l-n l-owner l-values :}
    ( set shared n owner -- )
    to l-owner to l-n to l-shared to l-set 0 to l-values l-set l-shared l-n l-owner ['] rdna-moe-batch/shared-worker gpu-chain-run
    l-owner 17 rdna-moe-batch/h gpu-host drop to l-values
    l-n 0 do l-values i 4 * + sf@ fdup 0e0 f< if fexp fdup 1e0 f+ f/ else fnegate fexp 1e0 f+ 1e0 fswap f/ then
    l-owner i rdna-moe-batch/wview gpu-host drop l-owner rdna-moe-batch/used 4 * + sf! loop ;

\ rdna-moe-batch helper: reduce worker.
: rdna-moe-batch/reduce-worker
    {: | l-shared l-n l-owner :}
    ( shared n owner -- )
    to l-owner to l-n to l-shared l-n 0 do mix-weighted-sum l-owner rdna-moe-batch/used l-shared if 1+ then l-owner rdna-moe-batch/hidden
    l-owner i rdna-moe-batch/aview l-owner i rdna-moe-batch/wview 0 l-owner i rdna-moe-batch/oview op-mix loop ;

\ rdna-moe-batch helper: moe batch create.
: moe-batch-create
    {: | l-input l-output l-hidden l-rows l-used l-n l-shared l-owner l-error :}
    ( input output hidden rows used token-capacity shared? -- owner )
    to l-shared to l-n to l-used to l-rows to l-hidden to l-output to l-input 0 to l-owner 0 to l-error
    l-n 1 rdna-moe-batch/token-limit 1+ within 0= s" batched MoE capacity must be 1..16" ?err
    l-used 1 65 within 0= l-used l-shared if 1+ then 64 > or s" batched MoE route count" ?err
    l-hidden tensor-count? drop l-rows tensor-count? drop
    l-input l-n l-hidden * 4 tensor-byte-product false tensor-buffer-check
    l-output l-n l-hidden * 4 tensor-byte-product true tensor-buffer-check l-input l-output tensor-disjoint
    rdna-moe-batch//owner allocate throw dup rdna-moe-batch//owner erase to l-owner rdna-moe-batch/magic l-owner ! l-hidden l-owner 1 rdna-moe-batch/field ! l-rows l-owner 2 rdna-moe-batch/field !
    l-used l-owner 3 rdna-moe-batch/field ! l-n l-owner 4 rdna-moe-batch/field ! l-used l-shared if 1+ then l-owner 5 rdna-moe-batch/field ! l-input l-owner 6 rdna-moe-batch/field ! l-output l-owner 7 rdna-moe-batch/field !
    l-owner ['] rdna-moe-batch/allocate-buffers catch to l-error l-error if drop l-owner rdna-moe-batch/cleanup l-owner free throw l-error throw then l-owner ;

\ rdna-moe-batch helper: moe batch close.
: moe-batch-close
    ( owner -- ) rdna-moe-batch/checked dup rdna-moe-batch/cleanup free throw ;

\ rdna-moe-batch helper: moe batch token?.
: moe-batch-token?
    {: | l-owner l-token :}
    ( owner token -- owner token )
    to l-token to l-owner l-owner rdna-moe-batch/checked drop l-token 0 l-owner rdna-moe-batch/capacity within 0= s" batched MoE token view index" ?err l-owner l-token ;

\ rdna-moe-batch helper: moe batch input.
: moe-batch-input
    ( owner token -- borrowed-handle ) moe-batch-token? rdna-moe-batch/xview ;

\ rdna-moe-batch helper: moe batch output.
: moe-batch-output
    ( owner token -- borrowed-handle ) moe-batch-token? rdna-moe-batch/oview ;

\ rdna-moe-batch helper: moe batch run.
: moe-batch-run
    {: | l-set l-gate l-up l-down l-ids l-weights l-shared l-n l-owner :}
    ( set gate up down ids probabilities shared tokens owner -- )
    to l-owner to l-n to l-shared to l-weights to l-ids to l-down to l-up to l-gate to l-set
    l-set l-gate l-up l-down l-ids l-weights l-shared l-n l-owner rdna-moe-batch/preflight
    0 0 moe-batch-profile l-weights l-n l-owner rdna-moe-batch/route-weights 0 1 moe-batch-profile
    1 0 moe-batch-profile l-set l-gate l-up l-ids l-n l-owner rdna-moe-batch/gates 1 1 moe-batch-profile
    2 0 moe-batch-profile tensor-swiglu l-owner 8 rdna-moe-batch/h l-owner 9 rdna-moe-batch/h l-owner 10 rdna-moe-batch/h l-n l-owner rdna-moe-batch/used * l-owner rdna-moe-batch/rows * op-binary 2 1 moe-batch-profile
    3 0 moe-batch-profile l-set l-down l-ids l-n l-owner rdna-moe-batch/downs 3 1 moe-batch-profile
    4 0 moe-batch-profile l-shared if l-set l-shared l-n l-owner rdna-moe-batch/shared-run then 4 1 moe-batch-profile
    5 0 moe-batch-profile l-shared l-n l-owner ['] rdna-moe-batch/reduce-worker gpu-chain-run 5 1 moe-batch-profile ;

