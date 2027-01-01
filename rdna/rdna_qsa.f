\ Firth port of rdna35/rdna_qsa.f.
\ Single-sequence gated QSA: verified short dense and explicit indexed rows.
\ No eviction. Selection is supplied by the learned indexer, pool=4/budget=2048.
\ magic.
$51534131 constant rdna-qsa/magic

\ record.
6 cells constant rdna-qsa//record

\ rdna-qsa helper: field.
: rdna-qsa/field
    cells + ;

\ rdna-qsa helper: checked.
: rdna-qsa/checked
    dup @ rdna-qsa/magic <> s" invalid short-QSA context" ?err ;

\ rdna-qsa helper: worker.
: rdna-qsa/worker
    {: | l-query l-gate l-output l-context l-work l-dim l-heads l-cache l-raw l-activated :}
    ( query gate output context work -- )
    to l-work to l-context to l-output to l-gate to l-query 0 to l-dim 0 to l-heads 0 to l-cache 0 to l-raw 0 to l-activated
    l-context 1 rdna-qsa/field @ to l-dim l-context 2 rdna-qsa/field @ to l-heads l-context 5 rdna-qsa/field @ to l-cache
    l-dim l-heads * 4 * l-work work-buffer to l-raw l-dim l-heads * 4 * l-work work-buffer to l-activated
    l-dim attention-code gpu-kernel l-query l-cache kv-keys l-cache kv-values l-raw attention-buffers
    l-dim l-heads l-context 3 rdna-qsa/field @ l-cache kv-capacity l-cache kv-length l-cache kv-length 1- attention-layout
    ['] attention-run catch >r attention-unbind r> throw
    nn-sigmoid l-gate 0 l-activated l-dim l-heads * 1 l-dim l-heads * 4 * 0 l-dim l-heads * 4 * 1e-6 op-nn
    tensor-multiply l-raw l-activated l-output l-dim l-heads * op-binary ;

\ rdna-qsa helper: qsa indexed create.
: qsa-indexed-create
    {: | l-dim l-heads l-kv l-capacity l-pool l-budget l-context :}
    ( D query-heads KV-heads capacity pool budget -- context )
    to l-budget to l-pool to l-capacity to l-kv to l-heads to l-dim 0 to l-context
    l-pool 4 <> l-budget 2048 <> or l-capacity 1 $80000000 within 0= or s" unsupported indexed QSA profile" ?err
    l-dim 1 257 within l-heads 0> and l-kv 0> and 0= s" invalid QSA geometry" ?err
    l-heads tensor-count? drop l-kv tensor-count? drop
    l-heads l-kv mod s" invalid QSA grouped heads" ?err
    l-heads l-kv / 32 tensor-byte-product drop l-heads l-dim 4 * tensor-byte-product drop
    rdna-qsa//record allocate throw dup rdna-qsa//record erase to l-context
    rdna-qsa/magic l-context ! l-dim l-context 1 rdna-qsa/field ! l-heads l-context 2 rdna-qsa/field ! l-kv l-context 3 rdna-qsa/field ! l-capacity l-context 4 rdna-qsa/field !
    l-dim l-kv l-capacity ['] kv-create catch ?dup if >r 2drop drop l-context free throw r> throw then l-context 5 rdna-qsa/field ! l-context ;

\ rdna-qsa helper: qsa short create.
: qsa-short-create
    {: | l-dim l-heads l-kv l-capacity l-pool l-budget :}
    ( D query-heads KV-heads capacity pool budget -- context )
    to l-budget to l-pool to l-capacity to l-kv to l-heads to l-dim
    l-capacity 1 129 within 0= s" unsupported QSA short profile" ?err
    l-dim l-heads l-kv l-capacity l-pool l-budget qsa-indexed-create ;

\ rdna-qsa helper: qsa short length.
: qsa-short-length
    ( context -- n ) rdna-qsa/checked 5 rdna-qsa/field @ kv-length ;

\ rdna-qsa helper: qsa short reset.
: qsa-short-reset
    ( context -- ) rdna-qsa/checked 5 rdna-qsa/field @ kv-reset ;

\ rdna-qsa helper: qsa short cache.
: qsa-short-cache
    ( context -- cache ) rdna-qsa/checked 5 rdna-qsa/field @ ;

\ rdna-qsa helper: qsa short close.
: qsa-short-close
    ( context -- ) rdna-qsa/checked dup 5 rdna-qsa/field @ kv-destroy free throw ;

\ rdna-qsa helper: qsa short rows.
: qsa-short-rows
    {: | l-context l-dest l-capacity :}
    ( context destination capacity -- count )
    to l-capacity to l-dest to l-context l-context qsa-short-length dup l-capacity > s" short QSA row destination" ?err
    dup 0 ?do i l-dest i cells + ! loop ;

\ Q/K already carry Q1 head norm/partial IMRoPE. Gate is the unactivated
\ per-query-channel projection. Preflight the entire append and result before
\ changing visibility; all source/output buffers are disjoint from the cache.
\ rdna-qsa helper: preflight.
: rdna-qsa/preflight
    {: | l-query l-key l-value l-gate l-output l-context l-cache l-dim l-heads l-width :}
    ( Q K V gate output context -- )
    to l-context to l-output to l-gate to l-value to l-key to l-query 0 to l-cache 0 to l-dim 0 to l-heads 0 to l-width l-context rdna-qsa/checked drop
    l-context 5 rdna-qsa/field @ to l-cache l-context 1 rdna-qsa/field @ to l-dim l-context 2 rdna-qsa/field @ to l-heads l-dim l-heads * 4 * to l-width
    l-cache kv-length l-context 4 rdna-qsa/field @ >= s" short QSA capacity reached" ?err
    l-query l-width false tensor-buffer-check l-gate l-width false tensor-buffer-check l-output l-width true tensor-buffer-check
    l-key l-dim l-context 3 rdna-qsa/field @ * 4 * false tensor-buffer-check l-value l-dim l-context 3 rdna-qsa/field @ * 4 * false tensor-buffer-check
    l-query l-output tensor-disjoint l-gate l-output tensor-disjoint l-key l-output tensor-disjoint l-value l-output tensor-disjoint
    l-output l-cache kv-keys tensor-disjoint l-output l-cache kv-values tensor-disjoint
    l-query l-cache kv-keys tensor-disjoint l-query l-cache kv-values tensor-disjoint
    l-gate l-cache kv-keys tensor-disjoint l-gate l-cache kv-values tensor-disjoint ;

\ Rows are strictly increasing I32 IDs in the post-append causal prefix.
\ rdna-qsa helper: check rows.
: rdna-qsa/check-rows
    {: | l-rows l-count l-context l-data l-previous l-row l-cache :}
    ( rows count context -- )
    to l-context to l-count to l-rows 0 to l-data 0 to l-previous 0 to l-row 0 to l-cache
    l-count 1 l-context qsa-short-length 2 + within 0= s" invalid QSA row count" ?err
    l-rows l-count 4 tensor-byte-product false tensor-buffer-check
    l-context qsa-short-cache to l-cache
    l-rows l-cache kv-keys tensor-disjoint l-rows l-cache kv-values tensor-disjoint
    l-rows gpu-host drop to l-data -1 to l-previous
    l-count 0 do l-data i 4 * + u32-field@ $ffffffff and to l-row
    l-row l-previous <= l-row l-cache kv-length > or s" noncanonical QSA row list" ?err l-row to l-previous loop ;

\ rdna-qsa helper: indexed worker.
: rdna-qsa/indexed-worker
    {: | l-query l-gate l-output l-rows l-count l-context l-work l-dim l-heads l-cache l-raw l-activated :}
    ( query gate output rows count context work -- )
    to l-work to l-context to l-count to l-rows to l-output to l-gate to l-query 0 to l-dim 0 to l-heads 0 to l-cache 0 to l-raw 0 to l-activated
    l-context 1 rdna-qsa/field @ to l-dim l-context 2 rdna-qsa/field @ to l-heads l-context 5 rdna-qsa/field @ to l-cache
    l-dim l-heads * 4 * l-work work-buffer to l-raw l-dim l-heads * 4 * l-work work-buffer to l-activated
    l-dim indexed-attention-code gpu-kernel
    l-query l-cache kv-keys l-cache kv-values l-raw l-rows indexed-attention-buffers
    l-dim l-heads l-context 3 rdna-qsa/field @ l-cache kv-capacity l-cache kv-length l-cache kv-length 1- l-count indexed-attention-layout
    ['] indexed-attention-run catch >r indexed-attention-unbind r> throw
    nn-sigmoid l-gate 0 l-activated l-dim l-heads * 1 l-dim l-heads * 4 * 0 l-dim l-heads * 4 * 1e-6 op-nn
    tensor-multiply l-raw l-activated l-output l-dim l-heads * op-binary ;

\ rdna-qsa helper: qsa short step.
: qsa-short-step
    {: | l-query l-key l-value l-gate l-output l-context :}
    ( Q K V gate output context -- )
    to l-context to l-output to l-gate to l-value to l-key to l-query
    l-query l-key l-value l-gate l-output l-context rdna-qsa/preflight
    l-key l-value l-context qsa-short-cache kv-append
    l-query l-gate l-output l-context 4 work-create ['] rdna-qsa/worker work-run ;

\ All row and buffer rejections happen before appending either K or V.
\ rdna-qsa helper: qsa indexed step.
: qsa-indexed-step
    {: | l-query l-key l-value l-gate l-output l-rows l-count l-context :}
    ( Q K V gate output rows count context -- )
    to l-context to l-count to l-rows to l-output to l-gate to l-value to l-key to l-query
    l-query l-key l-value l-gate l-output l-context rdna-qsa/preflight l-rows l-count l-context rdna-qsa/check-rows
    l-rows l-query tensor-disjoint l-rows l-key tensor-disjoint l-rows l-value tensor-disjoint
    l-rows l-gate tensor-disjoint l-rows l-output tensor-disjoint
    l-key l-value l-context qsa-short-cache kv-append
    l-query l-gate l-output l-rows l-count l-context 4 work-create ['] rdna-qsa/indexed-worker work-run ;

