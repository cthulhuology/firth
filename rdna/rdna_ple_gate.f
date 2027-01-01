\ Firth port of rdna35/rdna_ple_gate.f.
\ Per-stream PLE signed-root dot gate and broadcast value; FP32, wave32.
\ Storage for width.
variable rdna-ple-gate/width

\ Discard process-local runtime state in saved images.
rdna-ple-gate/width cell volatile

\ Storage for streams.
variable rdna-ple-gate/streams

\ Discard process-local runtime state in saved images.
rdna-ple-gate/streams cell volatile

\ Storage for key.
variable rdna-ple-gate/key

\ Discard process-local runtime state in saved images.
rdna-ple-gate/key cell volatile

\ Storage for query.
variable rdna-ple-gate/query

\ Discard process-local runtime state in saved images.
rdna-ple-gate/query cell volatile

\ Storage for value.
variable rdna-ple-gate/value

\ Discard process-local runtime state in saved images.
rdna-ple-gate/value cell volatile

\ Storage for output.
variable rdna-ple-gate/output

\ Discard process-local runtime state in saved images.
rdna-ple-gate/output cell volatile

\ Storage for scale bits.
create rdna-ple-gate/scale-bits 4 allot
rdna-ple-gate/scale-bits here over - volatile

\ rdna-ple-gate helper: vv.
: rdna-ple-gate/vv
    256 + ;

\ rdna-ple-gate helper: imm.
: rdna-ple-gate/imm
    128 + ;

\ rdna-ple-gate helper: arg.
: rdna-ple-gate/arg
    gpu-arguments + ;

\ rdna-ple-gate helper: mask,.
: rdna-ple-gate/mask,
    12 1 v-index-below, 26 wave-mask, ;

\ rdna-ple-gate helper: restore,.
: rdna-ple-gate/restore,
    26 wave-restore, ;

\ rdna-ple-gate helper: loop start,.
: rdna-ple-gate/loop-start,
    1 0 rdna-ple-gate/vv v-mov, 24 15 s-mov, flow-label dup flow-mark ;

\ rdna-ple-gate helper: loop end,.
: rdna-ple-gate/loop-end,
    1 32 rdna-ple-gate/imm 1 37 vop2, 24 24 1 rdna-ple-gate/imm s-sub, 24 0 rdna-ple-gate/imm s-cmp-eq, flow-scc0, ;

\ s4/6=normalized key/query, s8=shared value, s10=output; s12 width,
\ s14 row bytes, s15 trips,s16 scale bits. v2 stream,v3 row offset,v4 column,
\ v6/7 loaded values,v10 dot,v11 gate,v13/14 reduction and gate scratch.
\ rdna-ple-gate helper: ple gate code base.
: ple-gate-code-base
    ( -- elf bytes )
    reset-code flow-reset 2 3 v-mov,
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64, 10 0 24 s-load-b64,
    12 0 64 s-load-b32, 14 0 68 s-load-b32, 15 0 72 s-load-b32, 16 0 76 s-load-b32, wait-scalar,
    10 0 rdna-ple-gate/imm v-mov, rdna-ple-gate/loop-start,
    6 0 rdna-ple-gate/imm v-mov, 7 0 rdna-ple-gate/imm v-mov, rdna-ple-gate/mask,
    4 2 rdna-ple-gate/imm 1 24 vop2, 3 2 rdna-ple-gate/vv 14 v-mul-lo, 3 3 rdna-ple-gate/vv 4 37 vop2,
    6 3 4 0 global-load-b32, 7 3 6 0 global-load-b32, wait-loads, rdna-ple-gate/restore,
    6 6 7 rdna-fmul, 10 10 6 rdna-fadd, rdna-ple-gate/loop-end, 10 13 14 wave-sum,
    7 16 v-mov, 10 10 7 rdna-fmul,
    11 10 rdna-fabs, 7 $358637bd v-literal, 11 7 rdna-ple-gate/vv 11 16 vop2, 11 11 rdna-sqrt,
    7 11 rdna-fnegate, 10 rdna-ple-gate/vv 128 17 vopc, 11 11 rdna-ple-gate/vv 7 1 vop2,
    10 rdna-ple-gate/vv 128 18 vopc, 7 0 rdna-ple-gate/imm v-mov, 11 11 rdna-ple-gate/vv 7 1 vop2,
    11 11 7 8 9 gate-sigmoid,
    rdna-ple-gate/loop-start, rdna-ple-gate/mask,
    4 2 rdna-ple-gate/imm 1 24 vop2, 3 2 rdna-ple-gate/vv 14 v-mul-lo, 3 3 rdna-ple-gate/vv 4 37 vop2,
    6 4 8 0 global-load-b32, wait-loads, 6 6 11 rdna-fmul,
    3 6 10 0 global-store-b32, rdna-ple-gate/restore, rdna-ple-gate/loop-end,
    wait-stores, endpgm, flow-resolve elf-defaults 16 elf-vgprs ! true elf-workgroup-y ! code@ 128 make-code-object ;

\ rdna-ple-gate helper: ple gate code.
: ple-gate-code
    ( -- elf bytes ) 0 0 0 0 ['] ple-gate-code-base prepared-code ;

\ rdna-ple-gate helper: ple gate layout.
: ple-gate-layout
    ( width streams -- ) rdna-ple-gate/streams ! rdna-ple-gate/width ! ;

\ rdna-ple-gate helper: ple gate buffers.
: ple-gate-buffers
    ( key query value output -- )
    rdna-ple-gate/output ! rdna-ple-gate/value ! rdna-ple-gate/query ! rdna-ple-gate/key ! rdna-ple-gate/key @ 0 gpu-bind rdna-ple-gate/query @ 8 gpu-bind rdna-ple-gate/value @ 16 gpu-bind rdna-ple-gate/output @ 24 gpu-bind ;

\ rdna-ple-gate helper: ple gate unbind.
: ple-gate-unbind
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind 24 gpu-unbind ;

\ rdna-ple-gate helper: ple gate run.
: ple-gate-run
    {: | l-bytes :}
    gpu-argument-bytes 128 <> s" PLE gate requires 128-byte arguments" ?err
    rdna-ple-gate/width @ tensor-count? drop rdna-ple-gate/streams @ tensor-count? drop
    rdna-ple-gate/width @ rdna-ple-gate/streams @ * 4 tensor-byte-product to l-bytes
    rdna-ple-gate/key @ l-bytes false tensor-buffer-check rdna-ple-gate/query @ l-bytes false tensor-buffer-check
    rdna-ple-gate/value @ rdna-ple-gate/width @ 4 tensor-byte-product false tensor-buffer-check rdna-ple-gate/output @ l-bytes true tensor-buffer-check
    rdna-ple-gate/key @ rdna-ple-gate/output @ tensor-disjoint rdna-ple-gate/query @ rdna-ple-gate/output @ tensor-disjoint rdna-ple-gate/value @ rdna-ple-gate/output @ tensor-disjoint
    1e0 rdna-ple-gate/width @ s>f fsqrt f/ rdna-ple-gate/scale-bits sf!
    rdna-ple-gate/width @ 64 rdna-ple-gate/arg l! rdna-ple-gate/width @ 4 * 68 rdna-ple-gate/arg l! rdna-ple-gate/width @ 31 + 32 / 72 rdna-ple-gate/arg l! rdna-ple-gate/scale-bits u32-field@ 76 rdna-ple-gate/arg l!
    32 rdna-ple-gate/streams @ gpu-dispatch ;

