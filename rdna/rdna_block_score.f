\ Firth port of rdna35/rdna_block_score.f.
\ FP32 pooled-block scoring: sum_h(max(dot(Q[h], K[b]),0)*scale).
\ Contiguous [heads,width] query and [blocks,width] keys; one wave per block.
\ Storage for query.
variable rdna-block-score/query

\ Discard process-local runtime state in saved images.
rdna-block-score/query cell volatile

\ Storage for keys.
variable rdna-block-score/keys

\ Discard process-local runtime state in saved images.
rdna-block-score/keys cell volatile

\ Storage for output.
variable rdna-block-score/output

\ Discard process-local runtime state in saved images.
rdna-block-score/output cell volatile

\ Storage for dimension.
variable rdna-block-score/dimension

\ Discard process-local runtime state in saved images.
rdna-block-score/dimension cell volatile

\ Storage for heads.
variable rdna-block-score/heads

\ Discard process-local runtime state in saved images.
rdna-block-score/heads cell volatile

\ Storage for blocks.
variable rdna-block-score/blocks

\ Discard process-local runtime state in saved images.
rdna-block-score/blocks cell volatile

\ Storage for scale.
fvariable rdna-block-score/scale

\ Discard process-local runtime state in saved images.
rdna-block-score/scale cell volatile

\ Storage for scale32.
create rdna-block-score/scale32 4 allot
rdna-block-score/scale32 here over - volatile

\ rdna-block-score helper: arg.
: rdna-block-score/arg
    gpu-arguments + ;

\ s2=block, s4:5=Q, s8:9=K, s16:17=output; s12=D, s13=scale.
\ v0=lane, v2=block byte base, v4=head dot, v8=accumulated score.
\ v1/v3/v11=indices, v5/v6/v7=products, v9/v10=reduction scratch.
\ rdna-block-score helper: code base.
: rdna-block-score/code-base
    {: | l-width l-count :}
    ( width head-count -- elf bytes )
    to l-count to l-width reset-code flow-reset
    4 0 0 s-load-b64, 8 0 16 s-load-b64, 16 0 32 s-load-b64,
    12 0 48 s-load-b32, 13 0 52 s-load-b32, wait-scalar,
    14 129 s-mov, 15 l-width 4 * s-literal,
    2 2 15 v-mul-lo, 8 128 v-mov,
    l-count 0 do
    4 128 v-mov,
    l-width 31 + 32 / 0 do
    1 i 32 * v-literal, 1 257 0 37 vop2,
    3 130 1 24 vop2, 3 259 2 37 vop2,
    11 j l-width * 4 * i 128 * + v-literal,
    7 130 0 24 vop2, 11 267 7 37 vop2,
    5 128 v-mov, 6 128 v-mov,
    12 1 v-index-below, 26 wave-mask,
    5 11 4 0 global-load-b32, 6 3 8 0 global-load-b32, wait-loads,
    26 wave-restore, 7 5 6 rdna-fmul, 4 4 7 rdna-fadd,
    loop
    4 9 10 wave-sum, 4 128 4 16 vop2,
    10 13 v-mov, 4 4 10 rdna-fmul, 8 8 4 rdna-fadd,
    loop
    11 2 v-mov, 11 130 11 24 vop2,
    14 0 v-index-below, 26 wave-mask, 11 8 16 0 global-store-b32,
    26 wave-restore, wait-stores, endpgm, flow-resolve
    elf-defaults 16 elf-vgprs ! code@ 128 make-code-object ;

\ rdna-block-score helper: code.
: rdna-block-score/code
    ( width heads -- elf bytes ) 0 2 ['] rdna-block-score/code-base prepared-code ;

\ rdna-block-score helper: unbind.
: rdna-block-score/unbind
    0 gpu-unbind 16 gpu-unbind 32 gpu-unbind ;

\ rdna-block-score helper: run.
: rdna-block-score/run
    rdna-block-score/query @ 0 gpu-bind rdna-block-score/keys @ 16 gpu-bind rdna-block-score/output @ 32 gpu-bind
    rdna-block-score/dimension @ 48 rdna-block-score/arg l! rdna-block-score/scale f@ 52 rdna-block-score/arg sf!
    rdna-block-score/blocks @ 32 * 1 gpu-dispatch ;

\ rdna-block-score helper: block score prepare.
: block-score-prepare
    ( width heads -- ) rdna-block-score/code gpu-kernel ;

\ Positive finite scale; width 1..256, heads 1..16, positive block count.
\ Writes exactly count scores; extra key/output capacity remains untouched.
\ rdna-block-score helper: block score.
: block-score
    {: | l-q l-k l-scores l-width l-count l-n :}
    ( query keys scores width heads count -- ) ( F: scale -- )
    to l-n to l-count to l-width to l-scores to l-k to l-q
    rdna-block-score/scale f!
    l-width 1 257 within l-count 1 17 within and 0= s" unsupported block-score shape" ?err
    l-n tensor-count? drop l-n $7ffffff > s" block-score dispatch overflow" ?err
    rdna-block-score/scale f@ f0> 0= s" block-score scale must be positive" ?err
    rdna-block-score/scale f@ 3.402823466e38 f> s" block-score scale must be finite FP32" ?err
    rdna-block-score/scale f@ rdna-block-score/scale32 sf! rdna-block-score/scale32 sf@ f0> 0= s" block-score scale underflows FP32" ?err
    l-q l-width l-count 4 * tensor-byte-product false tensor-buffer-check
    l-k l-width l-n 4 * tensor-byte-product false tensor-buffer-check
    l-scores l-n 4 tensor-byte-product true tensor-buffer-check
    l-q l-scores tensor-disjoint l-k l-scores tensor-disjoint
    l-q rdna-block-score/query ! l-k rdna-block-score/keys ! l-scores rdna-block-score/output ! l-width rdna-block-score/dimension ! l-count rdna-block-score/heads ! l-n rdna-block-score/blocks !
    l-width l-count rdna-block-score/code gpu-kernel
    ['] rdna-block-score/run catch >r rdna-block-score/unbind r> throw ;

