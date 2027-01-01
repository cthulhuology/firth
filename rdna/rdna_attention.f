\ Firth port of rdna35/rdna_attention.f.
\ Single-query, causal FP32 grouped-query attention with online softmax.
\ Load asm/scalar/flow/math/memory/reduce/ELF/HSA/tensor_host first.
\ Q[Hq,D], K/V[capacity,Hkv,D], O[Hq,D], all contiguous and token-major.
\ Storage for query.
variable rdna-attention/query

\ Discard process-local runtime state in saved images.
rdna-attention/query cell volatile

\ Storage for keys.
variable rdna-attention/keys

\ Discard process-local runtime state in saved images.
rdna-attention/keys cell volatile

\ Storage for values.
variable rdna-attention/values

\ Discard process-local runtime state in saved images.
rdna-attention/values cell volatile

\ Storage for result.
variable rdna-attention/result

\ Discard process-local runtime state in saved images.
rdna-attention/result cell volatile

\ Storage for dimension.
variable rdna-attention/dimension

\ Discard process-local runtime state in saved images.
rdna-attention/dimension cell volatile

\ Storage for query heads.
variable rdna-attention/query-heads

\ Discard process-local runtime state in saved images.
rdna-attention/query-heads cell volatile

\ Storage for kv heads.
variable rdna-attention/kv-heads

\ Discard process-local runtime state in saved images.
rdna-attention/kv-heads cell volatile

\ Storage for capacity.
variable rdna-attention/capacity

\ Discard process-local runtime state in saved images.
rdna-attention/capacity cell volatile

\ Storage for length.
variable rdna-attention/length

\ Discard process-local runtime state in saved images.
rdna-attention/length cell volatile

\ Storage for position.
variable rdna-attention/position

\ Discard process-local runtime state in saved images.
rdna-attention/position cell volatile

\ Storage for compiled dimension.
variable rdna-attention/compiled-dimension

\ Discard process-local runtime state in saved images.
rdna-attention/compiled-dimension cell volatile

\ Storage for head bytes.
variable rdna-attention/head-bytes

\ Discard process-local runtime state in saved images.
rdna-attention/head-bytes cell volatile

\ Storage for query bytes.
variable rdna-attention/query-bytes

\ Discard process-local runtime state in saved images.
rdna-attention/query-bytes cell volatile

\ Storage for token bytes.
variable rdna-attention/token-bytes

\ Discard process-local runtime state in saved images.
rdna-attention/token-bytes cell volatile

\ Storage for cache bytes.
variable rdna-attention/cache-bytes

\ Discard process-local runtime state in saved images.
rdna-attention/cache-bytes cell volatile

\ Storage for indexed.
variable rdna-attention/indexed

\ Discard process-local runtime state in saved images.
rdna-attention/indexed cell volatile

\ Storage for selected.
variable rdna-attention/selected

\ Discard process-local runtime state in saved images.
rdna-attention/selected cell volatile

\ Storage for selected count.
variable rdna-attention/selected-count

\ Discard process-local runtime state in saved images.
rdna-attention/selected-count cell volatile

\ rdna-attention helper: args.
: rdna-attention/args
    gpu-argument-bytes 128 <> s" attention requires a 128-byte context" ?err gpu-arguments ;

\ rdna-attention helper: dim?.
: rdna-attention/dim?
    ( dim -- dim ) dup 1 257 within 0= s" attention dimension must be 1..256" ?err ;

\ rdna-attention helper: chunks.
: rdna-attention/chunks
    ( -- n ) rdna-attention/compiled-dimension @ 31 + 32 / ;

\ rdna-attention helper: scalar,.
: rdna-attention/scalar,
    ( target offset -- ) 0 swap s-load-b32, ;

\ rdna-attention helper: pointer,.
: rdna-attention/pointer,
    ( target offset -- ) 0 swap s-load-b64, ;

\ s[4:5]=Q,s[6:7]=K,s[8:9]=V,s[10:11]=O; s12=D,s13=Q head bytes,
\ s14=cache token bytes,s15=cache head bytes,s16=O head bytes,s17=Hq/Hkv,
\ s18=visited rows,s19=FP32 scale,s20=list cursor,s22=remaining,s26=EXEC save.
\ Indexed mode adds s[28:29]=row list, v22=selected token,v23=list byte offset.
\ v0=lane,v1=Q head,v2=cache head byte offset,v3=Q address,v4=token offset,
\ v5=cache address,v6=loaded K/V,v7=dot,v8=score,v9=running max,
\ v10=denominator,v11=rescale alpha,v12=new weight,v13/14=wave exchange,
\ v15=component bytes,v16=lane bytes,v17=output address,v18=math scratch,
\ v19=new max,v21=component index. Q lives in v24..31; numerator in v32..39.
\ Each wave holds one entire query head's state; no score matrix or LDS.
\ rdna-attention helper: arguments,.
: rdna-attention/arguments,
    4 0 rdna-attention/pointer, 6 8 rdna-attention/pointer, 8 16 rdna-attention/pointer, 10 24 rdna-attention/pointer,
    12 48 rdna-attention/scalar, 13 64 rdna-attention/scalar, 14 72 rdna-attention/scalar, 15 68 rdna-attention/scalar,
    16 76 rdna-attention/scalar, 17 80 rdna-attention/scalar, 18 60 rdna-attention/scalar, 19 84 rdna-attention/scalar,
    rdna-attention/indexed @ if 28 32 rdna-attention/pointer, then wait-scalar,
    1 3 v-mov, 1 257 17 v-mul-lo, 1 2 1 37 vop2,
    \ Q head=KVhead*ratio+inner.
    2 3 v-mov, 2 258 15 v-mul-lo,
    16 130 0 24 vop2, 20 128 s-mov, 22 18 s-mov, ;

\ Select one 32-component register tile. Tail lanes are masked ONLY around
\ memory; all 32 participate in the dot reduction and softmax recurrence.
\ rdna-attention helper: component,.
: rdna-attention/component,
    ( chunk -- )
    32 * dup 0= if drop 21 256 v-mov, else 21 swap v-literal, 21 277 0 37 vop2, then
    15 130 21 24 vop2, ;

\ rdna-attention helper: component mask,.
: rdna-attention/component-mask,
    12 21 v-index-below, 26 wave-mask, ;

\ rdna-attention helper: restore,.
: rdna-attention/restore,
    26 wave-restore, ;

\ rdna-attention helper: selected row,.
: rdna-attention/selected-row,
    rdna-attention/indexed @ if
    23 20 v-mov, 23 130 23 24 vop2,
    22 23 28 0 global-load-b32, wait-loads,
    then ;

\ rdna-attention helper: cache address,.
: rdna-attention/cache-address,
    rdna-attention/indexed @ if 4 278 v-mov, else 4 20 v-mov, then
    4 260 14 v-mul-lo,
    5 258 4 37 vop2, 5 271 5 37 vop2, ;

\ token pitch + KV head + component bytes.
\ Load Q once, initialize one numerator per component tile, then restore EXEC.
\ rdna-attention helper: query values,.
: rdna-attention/query-values,
    rdna-attention/chunks 0 do
    i rdna-attention/component, i 24 + 128 v-mov, i 32 + 128 v-mov,
    rdna-attention/component-mask,
    3 257 13 v-mul-lo, 3 271 3 37 vop2,
    i 24 + 3 4 0 global-load-b32, wait-loads, rdna-attention/restore,
    loop
    9 $ff800000 v-literal, 10 128 v-mov, ;

\ For the current token, sum Q*K over register tiles, then reduce the wave.
\ Neutral K tail lanes remain zero; Q tail registers were initialized to zero.
\ rdna-attention helper: score,.
: rdna-attention/score,
    7 128 v-mov,
    rdna-attention/chunks 0 do
    i rdna-attention/component, 6 128 v-mov, rdna-attention/component-mask, rdna-attention/cache-address,
    6 5 6 0 global-load-b32, wait-loads, rdna-attention/restore,
    7 i 24 + 6 7 false v-fma,
    loop
    7 13 14 wave-sum,
    18 19 v-mov, 8 7 18 rdna-fmul, ;

\ Online stable softmax: m'=max(m,s), alpha=exp(m-m'), p=exp(s-m').
\ l'=alpha*l+p; numerator'=alpha*numerator+p*V. The first alpha is zero.
\ rdna-attention helper: weights,.
: rdna-attention/weights,
    19 265 8 16 vop2,
    11 9 19 rdna-fsub, 11 11 18 rdna-exp,
    12 8 19 rdna-fsub, 12 12 18 rdna-exp,
    10 10 11 12 false v-fma, 9 275 v-mov, ;

\ rdna-attention helper: accumulate,.
: rdna-attention/accumulate,
    rdna-attention/chunks 0 do
    i rdna-attention/component, 6 128 v-mov, rdna-attention/component-mask, rdna-attention/cache-address,
    6 5 8 0 global-load-b32, wait-loads, rdna-attention/restore,
    i 32 + i 32 + 11 rdna-fmul,
    i 32 + 12 6 i 32 + false v-fma,
    loop ;

\ rdna-attention helper: output,.
: rdna-attention/output,
    18 266 42 vop1,
    rdna-attention/chunks 0 do
    i rdna-attention/component, rdna-attention/component-mask,
    17 257 16 v-mul-lo, 17 271 17 37 vop2,
    6 i 32 + 18 rdna-fmul, 17 6 10 0 global-store-b32, rdna-attention/restore,
    loop ;

\ rdna-attention helper: set policy.
: rdna-attention/set-policy
    ( head-dimension indexed? -- )
    swap rdna-attention/dim? rdna-attention/compiled-dimension ! 0<> rdna-attention/indexed ! ;

\ rdna-attention helper: compile attention.
: rdna-attention/compile-attention
    {: | l-again :}
    ( head-dimension indexed? -- elf bytes )
    rdna-attention/set-policy reset-code flow-reset rdna-attention/arguments, rdna-attention/query-values,
    flow-label to l-again l-again flow-mark rdna-attention/selected-row, rdna-attention/score, rdna-attention/weights, rdna-attention/accumulate,
    20 20 129 s-add, 22 22 129 s-sub, 22 128 s-cmp-eq, l-again flow-scc0,
    rdna-attention/output, wait-stores, endpgm, flow-resolve
    elf-defaults 40 elf-vgprs ! true elf-workgroup-y ! code@ 128 make-code-object ;

\ Compile a dimension-specialized head kernel, retaining its matching host
\ dimension and dense/indexed policy. Loading other cached ELF must restore
\ that policy, as with the existing dimension-specialized dense builder.
\ rdna-attention helper: attention policy!.
: attention-policy!
    ( head-dimension indexed? -- ) rdna-attention/set-policy ;

\ rdna-attention helper: attention code base.
: attention-code-base
    ( head-dimension -- elf bytes ) false rdna-attention/compile-attention ;

\ rdna-attention helper: attention code.
: attention-code
    ( dimension -- elf bytes ) dup false attention-policy! 0 0 1 ['] attention-code-base prepared-code ;

\ rdna-attention helper: indexed attention code base.
: indexed-attention-code-base
    ( head-dimension -- elf bytes ) true rdna-attention/compile-attention ;

\ rdna-attention helper: indexed attention code.
: indexed-attention-code
    ( dimension -- elf bytes ) dup true attention-policy! 0 0 1 ['] indexed-attention-code-base prepared-code ;

\ rdna-attention helper: attention buffers.
: attention-buffers
    ( Q K V O -- )
    rdna-attention/result ! rdna-attention/values ! rdna-attention/keys ! rdna-attention/query ! rdna-attention/args drop
    rdna-attention/query @ 0 gpu-bind rdna-attention/keys @ 8 gpu-bind rdna-attention/values @ 16 gpu-bind rdna-attention/result @ 24 gpu-bind ;

\ rdna-attention helper: attention layout.
: attention-layout
    ( head-dim Q-heads KV-heads cache-capacity cache-length query-position -- )
    rdna-attention/position ! rdna-attention/length ! rdna-attention/capacity ! rdna-attention/kv-heads ! rdna-attention/query-heads ! rdna-attention/dimension ! ;

\ rdna-attention helper: attention unbind.
: attention-unbind
    ( -- ) 0 gpu-unbind 8 gpu-unbind 16 gpu-unbind 24 gpu-unbind ;

\ rdna-attention helper: indexed attention buffers.
: indexed-attention-buffers
    ( Q K V O row-ids -- )
    rdna-attention/selected ! attention-buffers rdna-attention/selected @ 32 gpu-bind ;

\ rdna-attention helper: indexed attention layout.
: indexed-attention-layout
    ( D Hq Hkv capacity length position row-count -- )
    rdna-attention/selected-count ! attention-layout ;

\ rdna-attention helper: indexed attention unbind.
: indexed-attention-unbind
    attention-unbind 32 gpu-unbind ;

\ rdna-attention helper: validate layout.
: rdna-attention/validate-layout
    rdna-attention/args drop rdna-attention/dimension @ rdna-attention/dim? rdna-attention/compiled-dimension @ <>
    s" attention dimension does not match compiled kernel" ?err
    rdna-attention/query-heads @ tensor-count? drop rdna-attention/kv-heads @ tensor-count? drop
    rdna-attention/query-heads @ rdna-attention/kv-heads @ mod s" Q heads must be a multiple of KV heads" ?err
    rdna-attention/capacity @ tensor-count? drop rdna-attention/length @ tensor-count? drop
    rdna-attention/length @ rdna-attention/capacity @ > rdna-attention/position @ 0< or rdna-attention/position @ rdna-attention/length @ >= or
    s" attention position/length exceeds populated cache" ?err
    rdna-attention/query-heads @ rdna-attention/kv-heads @ / 32 tensor-byte-product $ffffffff >
    s" attention X grid exceeds u32" ?err
    rdna-attention/dimension @ 4 * rdna-attention/head-bytes !
    rdna-attention/query-heads @ rdna-attention/head-bytes @ tensor-byte-product rdna-attention/query-bytes !
    rdna-attention/kv-heads @ rdna-attention/head-bytes @ tensor-byte-product rdna-attention/token-bytes !
    rdna-attention/capacity @ rdna-attention/token-bytes @ tensor-byte-product rdna-attention/cache-bytes !
    rdna-attention/query @ rdna-attention/query-bytes @ false tensor-buffer-check rdna-attention/result @ rdna-attention/query-bytes @ true tensor-buffer-check
    rdna-attention/keys @ rdna-attention/cache-bytes @ false tensor-buffer-check rdna-attention/values @ rdna-attention/cache-bytes @ false tensor-buffer-check
    rdna-attention/query @ rdna-attention/result @ tensor-disjoint rdna-attention/keys @ rdna-attention/result @ tensor-disjoint rdna-attention/values @ rdna-attention/result @ tensor-disjoint ;

\ Checked first implementation: the serial host can read the row buffer after
\ the preceding GPU completion. No caller may mutate it until dispatch returns.
\ Compact, distinct causal I32 rows only; padding and empty lists reject.
\ rdna-attention helper: valid rows?.
: rdna-attention/valid-rows?
    {: | l-seen l-bytes l-data l-row l-mark l-bit l-valid :}
    ( -- flag )
    0 to l-seen 0 to l-bytes 0 to l-data 0 to l-row 0 to l-mark 0 to l-bit 0 to l-valid
    rdna-attention/position @ 8 + 8 / to l-bytes l-bytes allocate throw to l-seen l-seen l-bytes erase
    rdna-attention/selected @ gpu-host drop to l-data true to l-valid
    rdna-attention/selected-count @ 0 do
    l-data i 4 * + u32-field@ $ffffffff and to l-row
    l-row rdna-attention/position @ > if false to l-valid leave then
    l-seen l-row 3 rshift + to l-mark 1 l-row 7 and lshift to l-bit
    l-mark c@ l-bit and if false to l-valid leave then
    l-mark c@ l-bit or l-mark c!
    loop
    l-seen free throw l-valid ;

\ rdna-attention helper: prepare arguments.
: rdna-attention/prepare-arguments
    ( visible-count -- )
    rdna-attention/args 60 + l!
    rdna-attention/dimension @ rdna-attention/args 48 + l! rdna-attention/query-heads @ rdna-attention/args 52 + l! rdna-attention/kv-heads @ rdna-attention/args 56 + l!
    rdna-attention/head-bytes @ rdna-attention/args 64 + l! rdna-attention/head-bytes @ rdna-attention/args 68 + l!
    rdna-attention/token-bytes @ rdna-attention/args 72 + l! rdna-attention/head-bytes @ rdna-attention/args 76 + l!
    rdna-attention/query-heads @ rdna-attention/kv-heads @ / rdna-attention/args 80 + l!
    1e0 rdna-attention/dimension @ s>f fsqrt f/ rdna-attention/args 84 + sf! ;

\ rdna-attention helper: dispatch attention.
: rdna-attention/dispatch-attention
    rdna-attention/query-heads @ rdna-attention/kv-heads @ / 32 * rdna-attention/kv-heads @ gpu-dispatch ;

\ One query at an absolute cache position; only tokens 0..position are visible.
\ A longer populated cache is allowed, making causality independently testable.
\ No empty/all-masked query: at least its own token must already be appended.
\ rdna-attention helper: attention run.
: attention-run
    ( -- )
    rdna-attention/indexed @ s" dense attention requires dense compiled policy" ?err
    rdna-attention/validate-layout rdna-attention/position @ 1+ rdna-attention/prepare-arguments rdna-attention/dispatch-attention ;

\ The same FP32 online-softmax kernel walks only the supplied row list. This
\ primitive performs no learned scoring or selection, eviction or cache append.
\ rdna-attention helper: indexed attention run.
: indexed-attention-run
    ( -- )
    rdna-attention/indexed @ 0= s" indexed attention requires indexed compiled policy" ?err
    rdna-attention/validate-layout
    rdna-attention/selected-count @ tensor-count? rdna-attention/position @ 1+ > s" too many selected attention rows" ?err
    rdna-attention/selected @ rdna-attention/selected-count @ 4 tensor-byte-product false tensor-buffer-check
    rdna-attention/selected @ rdna-attention/result @ tensor-disjoint
    rdna-attention/valid-rows? 0= s" indexed attention rows must be unique causal I32 IDs" ?err
    rdna-attention/selected-count @ rdna-attention/prepare-arguments rdna-attention/dispatch-attention ;

