\ Firth port of rdna35/rdna_compute.f.
\ M0 direct-emission compute probes and ABI v1. Not a tensor operator library.
\ Load rdna_asm/scalar/flow, elf and hsa first. rdna_tensor.f belongs to M1/M2.
\ One serial context, FP32, positive byte strides, wave32, no LDS/scratch.
\ Storage for input a.
variable rdna-compute/input-a

\ Discard process-local runtime state in saved images.
rdna-compute/input-a cell volatile

\ Storage for input b.
variable rdna-compute/input-b

\ Discard process-local runtime state in saved images.
rdna-compute/input-b cell volatile

\ Storage for result.
variable rdna-compute/result

\ Discard process-local runtime state in saved images.
rdna-compute/result cell volatile

\ rdna-compute helper: args.
: rdna-compute/args
    ( -- a )
    gpu-argument-bytes 128 <> s" compute ABI requires 128-byte kernargs" ?err
    gpu-arguments ;

\ rdna-compute helper: field.
: rdna-compute/field
    ( offset -- u32 ) rdna-compute/args + u32-field@ ;

\ rdna-compute helper: u32?.
: rdna-compute/u32?
    ( u -- u ) dup 0< over $ffffffff > or s" compute field exceeds u32" ?err ;

\ rdna-compute helper: strided span.
: rdna-compute/strided-span
    {: | l-cols l-rows l-pitch l-step :}
    ( columns rows row-stride element-stride -- bytes )
    to l-step to l-pitch to l-rows to l-cols
    l-step 4 < l-step 3 and or l-pitch 3 and or s" invalid FP32 strides" ?err
    l-cols 1- $fffffffc l-step / > s" column offsets exceed u32" ?err
    l-cols 1- l-step * 4 +
    l-rows 1 > if
    dup l-pitch > s" overlapping rows are unsupported" ?err
    l-rows 1- $fffffffc l-pitch / > s" row offsets exceed u32" ?err
    l-rows 1- l-pitch * +
    then dup $100000000 > s" compute span exceeds u32 addressing" ?err ;

\ rdna-compute helper: checked view.
: rdna-compute/checked-view
    {: | l-handle l-cols l-rows l-pitch l-step :}
    ( handle columns rows pitch step -- address bytes )
    to l-step to l-pitch to l-rows to l-cols to l-handle
    l-cols l-rows l-pitch l-step rdna-compute/strided-span
    l-handle gpu-address rot over > s" compute view too small" ?err
    over 3 and s" misaligned FP32 GPU address" ?err ;

\ rdna-compute helper: alias check.
: rdna-compute/alias-check
    {: | l-source l-dest l-a l-an l-b l-bn :}
    ( input output -- )
    to l-dest to l-source
    l-source gpu-address l-dest gpu-address
    to l-bn to l-b to l-an to l-a
    l-a l-b = if exit then
    l-a l-b l-bn + u< l-b l-a l-an + u< and s" partially overlapping compute views" ?err ;

\ compute abi bytes.
128 constant compute-abi-bytes

\ compute abi version.
1 constant compute-abi-version

\ Bind all three owners/views and record their capacities. This generic probe
\ accepts exact in-place aliasing, but dispatch also checks identical strides.
\ rdna-compute helper: compute buffers.
: compute-buffers
    ( a b output -- )
    rdna-compute/result ! rdna-compute/input-b ! rdna-compute/input-a ! rdna-compute/args drop
    rdna-compute/input-a @ 0 gpu-bind rdna-compute/input-b @ 8 gpu-bind rdna-compute/result @ 16 gpu-bind
    rdna-compute/input-a @ gpu-address nip rdna-compute/args 24 + !
    rdna-compute/input-b @ gpu-address nip rdna-compute/args 32 + !
    rdna-compute/result @ gpu-address nip rdna-compute/args 40 + ! ;

\ Configure columns/rows and byte strides; logical N is checked on the host.
\ Positive row pitches must cover each row when rows>1. cols=0 is a host no-op.
\ rdna-compute helper: compute layout.
: compute-layout
    {: | l-cols l-rows l-ap l-bp l-op l-ae l-be l-oe :}
    ( cols rows a-row b-row out-row a-step b-step out-step -- )
    to l-oe to l-be to l-ae to l-op to l-bp to l-ap to l-rows to l-cols
    rdna-compute/args drop
    l-cols rdna-compute/u32? drop l-rows rdna-compute/u32? drop
    l-rows 0= s" compute rows must be positive" ?err
    l-cols if l-rows $ffffffff l-cols / > s" logical count exceeds u32" ?err then
    l-cols rdna-compute/args 48 + l! l-rows rdna-compute/args 52 + l! l-cols l-rows * rdna-compute/args 56 + l!
    l-ap rdna-compute/u32? rdna-compute/args 64 + l! l-bp rdna-compute/u32? rdna-compute/args 68 + l! l-op rdna-compute/u32? rdna-compute/args 72 + l!
    l-ae rdna-compute/u32? rdna-compute/args 76 + l! l-be rdna-compute/u32? rdna-compute/args 80 + l! l-oe rdna-compute/u32? rdna-compute/args 84 + l! ;

\ rdna-compute helper: compute scale!.
: compute-scale!
    ( -- ) ( F: alpha -- ) rdna-compute/args 88 + sf! ;

\ Compile add(kind=0) or scale(kind=1), using the same ABI/register ledger.
\ Entry s0:1=args,s2=X,s3=Y,v0=local X. Preserve IDs into s10/s11.
\ s4:5=A,s6:7=B,s8:9=out,s12/13=cols/rows,s15=trips;
\ s16..21=pitches/steps,s22=alpha,s24=counter,s25=grid stride;
\ s26=original EXEC,s27=temporary intersect. v1=column,v2=row,v3..5=offsets,
\ v6/7=inputs,v8=alpha,v9=address scratch. 16 VGPR allocation, no spills.
\ rdna-compute helper: compute code.
: compute-code
    {: | l-kind l-again l-done :}
    ( kind -- elf-address elf-size )
    dup 0 2 within 0= s" unknown compute probe" ?err
    flow-reset reset-code flow-label flow-label to l-done to l-again to l-kind
    10 2 133 s-shl, 11 3 s-mov,
    1 10 0 37 vop2, 2 11 v-mov,
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64,
    12 0 48 s-load-b32, 13 0 52 s-load-b32, 15 0 60 s-load-b32,
    16 0 64 s-load-b32, 17 0 68 s-load-b32, 18 0 72 s-load-b32,
    19 0 76 s-load-b32, 20 0 80 s-load-b32, 21 0 84 s-load-b32,
    22 0 88 s-load-b32, 25 0 96 s-load-b32, wait-scalar,
    24 15 s-mov, 8 22 v-mov,
    24 128 s-cmp-eq, l-done flow-scc1,
    l-again flow-mark
    13 2 v-index-below, 26 wave-mask,
    12 1 v-index-below, 27 wave-mask,
    3 257 19 v-mul-lo, 9 258 16 v-mul-lo, 3 259 9 37 vop2,
    5 257 21 v-mul-lo, 9 258 18 v-mul-lo, 5 261 9 37 vop2,
    6 3 4 0 global-load-b32,
    l-kind 0= if
    4 257 20 v-mul-lo, 9 258 17 v-mul-lo, 4 260 9 37 vop2,
    7 4 6 0 global-load-b32,
    then
    wait-loads,
    l-kind 0= if 6 262 7 3 vop2, else 6 262 8 8 vop2, then
    5 6 8 0 global-store-b32,
    26 wave-restore,
    1 25 1 37 vop2, 24 24 129 s-sub,
    24 128 s-cmp-eq, l-again flow-scc0,
    l-done flow-mark wait-stores, endpgm, flow-resolve
    elf-defaults 16 elf-vgprs ! true elf-workgroup-y !
    code@ compute-abi-bytes make-code-object ;

\ Validate host geometry/layout before submission. Zero N/trips does no work.
\ Repeated columns use a REAL uniform branch loop with physical-X stride;
\ each iteration masks both input loads and the output store with row/col bounds.
\ rdna-compute helper: compute run.
: compute-run
    {: | l-x l-y l-trips :}
    ( physical-x physical-y iterations -- )
    to l-trips to l-y to l-x
    rdna-compute/args drop l-x rdna-compute/u32? drop l-y rdna-compute/u32? drop l-trips rdna-compute/u32? drop
    56 rdna-compute/field 0= l-trips 0= or if exit then
    l-x 0= l-x 31 and or l-y 52 rdna-compute/field < or s" compute grid does not cover rows" ?err
    l-trips $ffffffff l-x / > s" grid-stride index would wrap" ?err
    l-x l-trips * 48 rdna-compute/field < s" compute loop does not cover columns" ?err
    rdna-compute/input-a @ gpu-access 1 and 0= rdna-compute/input-b @ gpu-access 1 and 0= or
    rdna-compute/result @ gpu-access 2 and 0= or s" incompatible compute buffer access" ?err
    rdna-compute/input-a @ 48 rdna-compute/field 52 rdna-compute/field 64 rdna-compute/field 76 rdna-compute/field rdna-compute/checked-view 2drop
    rdna-compute/input-b @ 48 rdna-compute/field 52 rdna-compute/field 68 rdna-compute/field 80 rdna-compute/field rdna-compute/checked-view 2drop
    rdna-compute/result @ 48 rdna-compute/field 52 rdna-compute/field 72 rdna-compute/field 84 rdna-compute/field rdna-compute/checked-view 2drop
    rdna-compute/input-a @ rdna-compute/result @ rdna-compute/alias-check rdna-compute/input-b @ rdna-compute/result @ rdna-compute/alias-check
    rdna-compute/input-a @ gpu-address drop rdna-compute/result @ gpu-address drop = if
    64 rdna-compute/field 72 rdna-compute/field <> 76 rdna-compute/field 84 rdna-compute/field <> or
    s" in-place A strides differ" ?err
    then
    rdna-compute/input-b @ gpu-address drop rdna-compute/result @ gpu-address drop = if
    68 rdna-compute/field 72 rdna-compute/field <> 80 rdna-compute/field 84 rdna-compute/field <> or
    s" in-place B strides differ" ?err
    then
    l-trips rdna-compute/args 60 + l! l-x rdna-compute/args 96 + l!
    l-x l-y gpu-dispatch ;

