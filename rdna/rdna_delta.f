\ Firth port of rdna35/rdna_delta.f.
\ Scalar-gated DeltaNet update, single token, FP32 state in GGML's transpose.
\ State [key,value,head]: each wave owns one contiguous key row for one value.
\ Q/K head broadcast is head modulo Hk, not head divided by Hv/Hk.
\ Storage for width.
variable rdna-delta/width

\ Discard process-local runtime state in saved images.
rdna-delta/width cell volatile

\ Storage for kh.
variable rdna-delta/kh

\ Discard process-local runtime state in saved images.
rdna-delta/kh cell volatile

\ Storage for vh.
variable rdna-delta/vh

\ Discard process-local runtime state in saved images.
rdna-delta/vh cell volatile

\ Storage for compiled width.
variable rdna-delta/compiled-width

\ Discard process-local runtime state in saved images.
rdna-delta/compiled-width cell volatile

\ Storage for compiled kh.
variable rdna-delta/compiled-kh

\ Discard process-local runtime state in saved images.
rdna-delta/compiled-kh cell volatile

\ Storage for scale bits.
create rdna-delta/scale-bits 4 allot
rdna-delta/scale-bits here over - volatile

\ Storage for query.
variable rdna-delta/query

\ Discard process-local runtime state in saved images.
rdna-delta/query cell volatile

\ Storage for key.
variable rdna-delta/key

\ Discard process-local runtime state in saved images.
rdna-delta/key cell volatile

\ Storage for value.
variable rdna-delta/value

\ Discard process-local runtime state in saved images.
rdna-delta/value cell volatile

\ Storage for gate.
variable rdna-delta/gate

\ Discard process-local runtime state in saved images.
rdna-delta/gate cell volatile

\ Storage for beta.
variable rdna-delta/beta

\ Discard process-local runtime state in saved images.
rdna-delta/beta cell volatile

\ Storage for state.
variable rdna-delta/state

\ Discard process-local runtime state in saved images.
rdna-delta/state cell volatile

\ Storage for output.
variable rdna-delta/output

\ Discard process-local runtime state in saved images.
rdna-delta/output cell volatile

\ rdna-delta helper: vv.
: rdna-delta/vv
    256 + ;

\ rdna-delta helper: imm.
: rdna-delta/imm
    128 + ;

\ rdna-delta helper: arg.
: rdna-delta/arg
    gpu-arguments + ;

\ rdna-delta helper: constant,.
: rdna-delta/constant,
    ( target value -- ) dup 0 65 within if 128 + v-mov, else v-literal, then ;

\ rdna-delta helper: shape.
: rdna-delta/shape
    rdna-delta/width @ 1 257 within 0= s" DeltaNet width must be 1..256" ?err
    rdna-delta/kh @ 1 65 within 0= rdna-delta/kh @ rdna-delta/kh @ 1- and 0<> or s" DeltaNet Q/K heads must be powers of two <=64" ?err
    rdna-delta/vh @ tensor-count? drop rdna-delta/vh @ rdna-delta/kh @ mod s" DeltaNet head broadcast mismatch" ?err ;

\ rdna-delta helper: mask,.
: rdna-delta/mask,
    20 23 v-index-below, 26 wave-mask, ;

\ rdna-delta helper: restore,.
: rdna-delta/restore,
    26 wave-restore, ;

\ rdna-delta helper: chunk,.
: rdna-delta/chunk,
    ( i -- )
    32 * dup if 23 swap rdna-delta/constant, 23 23 rdna-delta/vv 0 37 vop2, else drop 23 0 rdna-delta/vv v-mov, then
    16 2 rdna-delta/imm 23 24 vop2,
    3 16 rdna-delta/vv 4 37 vop2, 5 16 rdna-delta/vv 2 37 vop2, ;

\ v0 lane; v1 value index; v2 key-head byte base; v4 state-row base;
\ v3/5 current state/QK offsets; v6 V/O offset; v7 head scalar offset;
\ v10 prediction; v11 correction; v12 output sum; v13/14 reduction scratch;
\ v17 value, v18 decay, v19 beta, v21 exp scratch, v22 1/sqrt(D), v23 column;
\ v24..31 state tiles, v32..39 K tiles, v40..47 Q tiles (up to 8*32).
\ rdna-delta helper: delta select.
: delta-select
    ( dimension QK-heads -- )
    rdna-delta/compiled-kh ! rdna-delta/compiled-width ! rdna-delta/compiled-width @ rdna-delta/width ! rdna-delta/compiled-kh @ rdna-delta/kh ! rdna-delta/kh @ rdna-delta/vh ! rdna-delta/shape ;

\ rdna-delta helper: delta code.
: delta-code
    ( dimension QK-heads -- elf bytes )
    delta-select reset-code flow-reset
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64,
    10 0 24 s-load-b64, 12 0 32 s-load-b64, 14 0 40 s-load-b64, 16 0 48 s-load-b64,
    rdna-delta/width @ 64 > if 20 rdna-delta/width @ s-literal, else 20 rdna-delta/width @ rdna-delta/imm s-mov, then
    wait-scalar, 1 2 v-mov, 7 3 v-mov,
    2 rdna-delta/kh @ 1- rdna-delta/constant, 2 2 rdna-delta/vv 7 27 vop2,
    21 rdna-delta/width @ 4 * rdna-delta/constant, 2 2 rdna-delta/vv 21 rdna-delta/vv v-mul-lo,
    4 7 rdna-delta/vv 21 rdna-delta/vv v-mul-lo,
    \ v6 must add the value index in bytes, not elements.
    6 2 rdna-delta/imm 1 24 vop2, 4 4 rdna-delta/vv 6 37 vop2, 6 4 rdna-delta/vv v-mov,
    \ The state-row stride is D floats; v6 already contains (head*D+j)*4.
    21 rdna-delta/width @ rdna-delta/constant, 4 6 rdna-delta/vv 21 rdna-delta/vv v-mul-lo,
    7 2 rdna-delta/imm 7 24 vop2,
    17 6 8 0 global-load-b32, 18 7 10 0 global-load-b32, 19 7 12 0 global-load-b32,
    wait-loads, 18 18 21 rdna-exp,
    1e0 rdna-delta/width @ s>f fsqrt f/ rdna-delta/scale-bits sf!
    rdna-delta/width @ 1 = if 22 242 v-mov, else rdna-delta/width @ 4 = if 22 240 v-mov, else 22 rdna-delta/scale-bits u32-field@ v-literal, then then
    10 0 rdna-delta/imm v-mov,
    rdna-delta/width @ 31 + 32 / 0 do
    i rdna-delta/chunk, i 24 + 0 rdna-delta/imm v-mov, i 32 + 0 rdna-delta/imm v-mov, i 40 + 0 rdna-delta/imm v-mov,
    rdna-delta/mask, i 24 + 3 14 0 global-load-b32, i 32 + 5 6 0 global-load-b32, i 40 + 5 4 0 global-load-b32,
    wait-loads, i 24 + i 24 + 18 rdna-fmul, rdna-delta/restore,
    10 i 24 + i 32 + 10 false v-fma,
    loop
    10 13 14 wave-sum, 11 17 10 rdna-fsub, 11 11 19 rdna-fmul, 12 0 rdna-delta/imm v-mov,
    rdna-delta/width @ 31 + 32 / 0 do
    i rdna-delta/chunk, i 24 + i 32 + 11 i 24 + false v-fma,
    rdna-delta/mask, 3 i 24 + 14 0 global-store-b32, rdna-delta/restore,
    12 i 24 + i 40 + 12 false v-fma,
    loop
    12 13 14 wave-sum, 12 12 22 rdna-fmul,
    1 rdna-delta/imm 0 76 vopc, 26 wave-mask, 6 12 16 0 global-store-b32, rdna-delta/restore,
    wait-stores, endpgm, flow-resolve elf-defaults 48 elf-vgprs ! true elf-workgroup-y !
    code@ 128 make-code-object ;

\ rdna-delta helper: delta layout.
: delta-layout
    ( dimension QK-heads value-heads -- ) rdna-delta/vh ! rdna-delta/kh ! rdna-delta/width ! rdna-delta/shape ;

\ rdna-delta helper: delta buffers.
: delta-buffers
    ( Q K V log-decay beta state output -- )
    rdna-delta/output ! rdna-delta/state ! rdna-delta/beta ! rdna-delta/gate ! rdna-delta/value ! rdna-delta/key ! rdna-delta/query !
    rdna-delta/query @ 0 gpu-bind rdna-delta/key @ 8 gpu-bind rdna-delta/value @ 16 gpu-bind rdna-delta/gate @ 24 gpu-bind
    rdna-delta/beta @ 32 gpu-bind rdna-delta/state @ 40 gpu-bind rdna-delta/output @ 48 gpu-bind ;

\ rdna-delta helper: delta unbind.
: delta-unbind
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind 24 gpu-unbind 32 gpu-unbind 40 gpu-unbind 48 gpu-unbind ;

\ rdna-delta helper: delta run.
: delta-run
    gpu-argument-bytes 128 <> s" DeltaNet requires 128-byte arguments" ?err rdna-delta/shape
    rdna-delta/width @ rdna-delta/compiled-width @ <> rdna-delta/kh @ rdna-delta/compiled-kh @ <> or s" DeltaNet shape differs from compiled kernel" ?err
    rdna-delta/query @ rdna-delta/width @ rdna-delta/kh @ * 4 tensor-byte-product false tensor-buffer-check
    rdna-delta/key @ rdna-delta/width @ rdna-delta/kh @ * 4 tensor-byte-product false tensor-buffer-check
    rdna-delta/value @ rdna-delta/width @ rdna-delta/vh @ * 4 tensor-byte-product false tensor-buffer-check
    rdna-delta/gate @ rdna-delta/vh @ 4 tensor-byte-product false tensor-buffer-check rdna-delta/beta @ rdna-delta/vh @ 4 tensor-byte-product false tensor-buffer-check
    rdna-delta/state @ rdna-delta/width @ rdna-delta/vh @ * rdna-delta/width @ 4 * tensor-byte-product true tensor-buffer-check
    rdna-delta/output @ rdna-delta/width @ rdna-delta/vh @ * 4 tensor-byte-product true tensor-buffer-check
    rdna-delta/query @ rdna-delta/state @ tensor-disjoint rdna-delta/key @ rdna-delta/state @ tensor-disjoint rdna-delta/value @ rdna-delta/state @ tensor-disjoint
    rdna-delta/gate @ rdna-delta/state @ tensor-disjoint rdna-delta/beta @ rdna-delta/state @ tensor-disjoint rdna-delta/state @ rdna-delta/output @ tensor-disjoint
    rdna-delta/query @ rdna-delta/output @ tensor-disjoint rdna-delta/key @ rdna-delta/output @ tensor-disjoint rdna-delta/value @ rdna-delta/output @ tensor-disjoint
    rdna-delta/gate @ rdna-delta/output @ tensor-disjoint rdna-delta/beta @ rdna-delta/output @ tensor-disjoint
    rdna-delta/width @ 32 * rdna-delta/vh @ gpu-dispatch ;

