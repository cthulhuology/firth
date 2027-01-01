\ Firth port of rdna35/rdna_kpool.f.
\ Shared streaming raw-key mean and transactional finalized-key cache.
\ Requires tensor_host, NN/ops, work scopes and the standard assembler/HSA.
\ magic.
$4b504f31 constant rdna-kpool/magic

\ owner.
9 cells constant rdna-kpool//owner

\ Storage for mean input.
variable rdna-kpool/mean-input

\ Discard process-local runtime state in saved images.
rdna-kpool/mean-input cell volatile

\ Storage for mean output.
variable rdna-kpool/mean-output

\ Discard process-local runtime state in saved images.
rdna-kpool/mean-output cell volatile

\ Storage for mean width.
variable rdna-kpool/mean-width

\ Discard process-local runtime state in saved images.
rdna-kpool/mean-width cell volatile

\ Storage for mean rows.
variable rdna-kpool/mean-rows

\ Discard process-local runtime state in saved images.
rdna-kpool/mean-rows cell volatile

\ rdna-kpool helper: field.
: rdna-kpool/field
    cells + ;

\ rdna-kpool helper: checked.
: rdna-kpool/checked
    dup @ rdna-kpool/magic <> s" invalid key-pool owner" ?err ;

\ rdna-kpool helper: arg.
: rdna-kpool/arg
    gpu-arguments + ;

\ rdna-kpool helper: mean code base.
: rdna-kpool/mean-code-base
    {: | l-again l-done :}
    ( -- elf bytes )
    reset-code flow-reset
    4 0 0 s-load-b64, 8 0 16 s-load-b64,
    12 0 48 s-load-b32, 13 0 52 s-load-b32, 14 0 64 s-load-b32, 15 0 88 s-load-b32, wait-scalar,
    1 2 v-mov, 1 133 1 24 vop2, 1 257 0 37 vop2,
    12 1 v-index-below, 26 wave-mask,
    7 130 1 24 vop2, 3 263 v-mov,
    5 3 4 0 global-load-b32, wait-loads,
    22 13 129 s-sub,
    flow-label flow-label to l-done to l-again
    22 128 s-cmp-eq, l-done flow-scc1,
    l-again flow-mark 3 14 3 37 vop2,
    4 3 4 0 global-load-b32, wait-loads, 5 5 4 rdna-fadd,
    22 22 129 s-sub, 22 128 s-cmp-eq, l-again flow-scc0,
    l-done flow-mark 6 15 v-mov, 5 5 6 rdna-fmul,
    7 5 8 0 global-store-b32, 26 wave-restore,
    wait-stores, endpgm, flow-resolve elf-defaults 8 elf-vgprs ! code@ 128 make-code-object ;

\ rdna-kpool helper: mean code.
: rdna-kpool/mean-code
    0 0 0 0 ['] rdna-kpool/mean-code-base prepared-code ;

\ rdna-kpool helper: mean unbind.
: rdna-kpool/mean-unbind
    0 gpu-unbind 16 gpu-unbind ;

\ rdna-kpool helper: mean run.
: rdna-kpool/mean-run
    rdna-kpool/mean-input @ rdna-kpool/mean-width @ rdna-kpool/mean-rows @ 4 * tensor-byte-product false tensor-buffer-check
    rdna-kpool/mean-output @ rdna-kpool/mean-width @ 4 tensor-byte-product true tensor-buffer-check
    rdna-kpool/mean-input @ rdna-kpool/mean-output @ tensor-disjoint
    rdna-kpool/mean-width @ 48 rdna-kpool/arg l! rdna-kpool/mean-rows @ 52 rdna-kpool/arg l! rdna-kpool/mean-width @ 4 * 64 rdna-kpool/arg l!
    1e0 rdna-kpool/mean-rows @ s>f f/ 88 rdna-kpool/arg sf!
    rdna-kpool/mean-width @ 31 + 32 / 32 * 1 gpu-dispatch ;

\ rdna-kpool helper: copy.
: rdna-kpool/copy
    {: | l-source l-output l-width :}
    ( source output width -- )
    to l-width to l-output to l-source
    nn-copy l-source 0 l-output l-width 1 l-width 4 * 0 l-width 4 * 1e-6 op-nn ;

\ rdna-kpool helper: cleanup.
: rdna-kpool/cleanup
    {: | l-owner :}
    ( owner -- )
    to l-owner 8 5 do l-owner i rdna-kpool/field @ ?dup if gpu-free 0 l-owner i rdna-kpool/field ! then loop ;

\ rdna-kpool helper: allocate owner.
: rdna-kpool/allocate-owner
    {: | l-owner :}
    ( owner -- )
    to l-owner
    l-owner 1 rdna-kpool/field @ l-owner 2 rdna-kpool/field @ 4 * tensor-byte-product gpu-buffer l-owner 5 rdna-kpool/field !
    l-owner 1 rdna-kpool/field @ 4 tensor-byte-product gpu-buffer l-owner 6 rdna-kpool/field !
    l-owner 3 rdna-kpool/field @ l-owner 2 rdna-kpool/field @ / 1 max l-owner 1 rdna-kpool/field @ 4 * tensor-byte-product gpu-buffer l-owner 7 rdna-kpool/field ! ;

\ rdna-kpool helper: stage worker.
: rdna-kpool/stage-worker
    {: | l-source l-owner l-work l-target :}
    ( source owner work -- mean|0 )
    to l-work to l-owner to l-source 0 to l-target
    l-owner 5 rdna-kpool/field @ l-owner 4 rdna-kpool/field @ l-owner 2 rdna-kpool/field @ mod l-owner 1 rdna-kpool/field @ * 4 *
    l-owner 1 rdna-kpool/field @ 4 * l-work work-view to l-target
    l-source l-target l-owner 1 rdna-kpool/field @ rdna-kpool/copy
    l-owner 4 rdna-kpool/field @ 1+ l-owner 2 rdna-kpool/field @ mod if 0 exit then
    l-owner 5 rdna-kpool/field @ rdna-kpool/mean-input ! l-owner 6 rdna-kpool/field @ rdna-kpool/mean-output !
    l-owner 1 rdna-kpool/field @ rdna-kpool/mean-width ! l-owner 2 rdna-kpool/field @ rdna-kpool/mean-rows !
    rdna-kpool/mean-code gpu-kernel rdna-kpool/mean-input @ 0 gpu-bind rdna-kpool/mean-output @ 16 gpu-bind
    ['] rdna-kpool/mean-run catch >r rdna-kpool/mean-unbind r> throw l-owner 6 rdna-kpool/field @ ;

\ rdna-kpool helper: commit worker.
: rdna-kpool/commit-worker
    {: | l-finalized l-owner l-work l-target :}
    ( finalized owner work -- )
    to l-work to l-owner to l-finalized 0 to l-target
    l-owner 7 rdna-kpool/field @ l-owner 4 rdna-kpool/field @ l-owner 2 rdna-kpool/field @ / l-owner 1 rdna-kpool/field @ * 4 *
    l-owner 1 rdna-kpool/field @ 4 * l-work work-view to l-target
    l-finalized l-target l-owner 1 rdna-kpool/field @ rdna-kpool/copy ;

\ rdna-kpool helper: kpool prepare.
: kpool-prepare
    rdna-kpool/mean-code gpu-kernel ;

\ Fields: magic,width,block-size,token-capacity,committed steps,raw,mean,pooled,staged.
\ rdna-kpool helper: kpool create.
: kpool-create
    {: | l-width l-block l-capacity l-owner l-error :}
    ( width block-size token-capacity -- owner )
    to l-capacity to l-block to l-width 0 to l-owner 0 to l-error
    l-width 1 257 within l-block 1 33 within and 0= s" unsupported key-pool shape" ?err
    l-capacity tensor-count? drop
    l-width l-block 4 * tensor-byte-product drop
    l-capacity l-block / 1 max l-width 4 * tensor-byte-product drop
    rdna-kpool//owner allocate throw to l-owner l-owner rdna-kpool//owner erase rdna-kpool/magic l-owner !
    l-width l-owner 1 rdna-kpool/field ! l-block l-owner 2 rdna-kpool/field ! l-capacity l-owner 3 rdna-kpool/field !
    l-owner ['] rdna-kpool/allocate-owner catch ?dup if to l-error drop l-owner rdna-kpool/cleanup l-owner free throw l-error throw then l-owner ;

\ rdna-kpool helper: kpool width.
: kpool-width
    rdna-kpool/checked 1 rdna-kpool/field @ ;

\ rdna-kpool helper: kpool block.
: kpool-block
    rdna-kpool/checked 2 rdna-kpool/field @ ;

\ rdna-kpool helper: kpool capacity.
: kpool-capacity
    rdna-kpool/checked 3 rdna-kpool/field @ ;

\ rdna-kpool helper: kpool position.
: kpool-position
    rdna-kpool/checked 4 rdna-kpool/field @ ;

\ rdna-kpool helper: kpool count.
: kpool-count
    dup kpool-position swap kpool-block / ;

\ rdna-kpool helper: kpool tail count.
: kpool-tail-count
    dup kpool-position swap kpool-block mod ;

\ rdna-kpool helper: kpool raw.
: kpool-raw
    rdna-kpool/checked 5 rdna-kpool/field @ ;

\ rdna-kpool helper: kpool mean.
: kpool-mean
    rdna-kpool/checked 6 rdna-kpool/field @ ;

\ rdna-kpool helper: kpool buffer.
: kpool-buffer
    rdna-kpool/checked 7 rdna-kpool/field @ ;

\ rdna-kpool helper: kpool staged?.
: kpool-staged?
    rdna-kpool/checked 8 rdna-kpool/field @ 0<> ;

\ Stage writes only the next invisible raw slot. A completed block returns its
\ arithmetic mean; callers normalize/rotate it before committing the final key.
\ rdna-kpool helper: kpool stage.
: kpool-stage
    {: | l-source l-owner l-mean :}
    ( raw-key owner -- mean|0 )
    to l-owner to l-source 0 to l-mean l-owner rdna-kpool/checked drop
    l-owner kpool-staged? s" key-pool stage already pending" ?err
    l-owner kpool-position l-owner kpool-capacity >= s" key-pool capacity reached" ?err
    l-source l-owner kpool-width 4 * false tensor-buffer-check
    l-source l-owner kpool-raw tensor-disjoint l-source l-owner kpool-mean tensor-disjoint
    l-source l-owner kpool-buffer tensor-disjoint
    l-source l-owner 2 work-create ['] rdna-kpool/stage-worker work-run to l-mean
    true l-owner 8 rdna-kpool/field ! l-mean ;

\ rdna-kpool helper: kpool commit.
: kpool-commit
    {: | l-finalized l-owner :}
    ( finalized-key|0 owner -- )
    to l-owner to l-finalized l-owner rdna-kpool/checked drop
    l-owner kpool-staged? 0= s" key-pool commit requires stage" ?err
    l-owner kpool-position 1+ l-owner kpool-block mod 0= if
    l-finalized 0= s" completed key-pool block requires finalized key" ?err
    l-finalized l-owner kpool-width 4 * false tensor-buffer-check
    l-finalized l-owner kpool-buffer tensor-disjoint
    l-finalized l-owner 2 work-create ['] rdna-kpool/commit-worker work-run
    else l-finalized 0<> s" incomplete key-pool block cannot commit pooled key" ?err then
    1 l-owner 4 rdna-kpool/field +! false l-owner 8 rdna-kpool/field ! ;

\ rdna-kpool helper: kpool abort.
: kpool-abort
    rdna-kpool/checked 8 rdna-kpool/field false swap ! ;

\ rdna-kpool helper: kpool reset.
: kpool-reset
    rdna-kpool/checked dup 4 rdna-kpool/field 0 swap ! 8 rdna-kpool/field false swap ! ;

\ rdna-kpool helper: kpool close.
: kpool-close
    rdna-kpool/checked dup rdna-kpool/cleanup dup 0 swap ! free throw ;

