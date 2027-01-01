\ Firth port of rdna35/rdna_mix.f.
\ Stream mixing: sigmoid-gated mean, weighted expert sum, residual injection.
\ Packed FP32 rows [width,streams]. No GGUF, Qwen or allocation policy.
\ mix gated mean.
0 constant mix-gated-mean

\ mix weighted sum.
1 constant mix-weighted-sum

\ mix residual.
2 constant mix-residual

\ Storage for mode.
variable rdna-mix/mode

\ Discard process-local runtime state in saved images.
rdna-mix/mode cell volatile

\ Storage for streams.
variable rdna-mix/streams

\ Discard process-local runtime state in saved images.
rdna-mix/streams cell volatile

\ Storage for width.
variable rdna-mix/width

\ Discard process-local runtime state in saved images.
rdna-mix/width cell volatile

\ Storage for a.
variable rdna-mix/a

\ Discard process-local runtime state in saved images.
rdna-mix/a cell volatile

\ Storage for b.
variable rdna-mix/b

\ Discard process-local runtime state in saved images.
rdna-mix/b cell volatile

\ Storage for y.
variable rdna-mix/y

\ Discard process-local runtime state in saved images.
rdna-mix/y cell volatile

\ Storage for injection.
variable rdna-mix/injection

\ Discard process-local runtime state in saved images.
rdna-mix/injection cell volatile

\ Storage for scale bits.
create rdna-mix/scale-bits 4 allot
rdna-mix/scale-bits here over - volatile

\ rdna-mix helper: vv.
: rdna-mix/vv
    256 + ;

\ rdna-mix helper: imm.
: rdna-mix/imm
    128 + ;

\ rdna-mix helper: arg.
: rdna-mix/arg
    gpu-arguments + ;

\ rdna-mix helper: shape.
: rdna-mix/shape
    rdna-mix/streams @ 1 65 within 0= s" stream count must be 1..64" ?err rdna-mix/width @ tensor-count? drop ;

\ v1 channel, v3 channel bytes, v4 stream offset, v6 x/residual, v7 gate/weight,
\ v8..10 gate scratch, v11 accumulator, v12 block output. s12=width, s13=row bytes.
\ rdna-mix helper: mix select.
: mix-select
    ( operation stream-count -- ) rdna-mix/streams ! dup 0 3 within 0= s" invalid stream operation" ?err rdna-mix/mode ! 1 rdna-mix/width ! rdna-mix/shape ;

\ rdna-mix helper: mix code base.
: mix-code-base
    ( operation stream-count -- elf bytes )
    mix-select
    reset-code flow-reset
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64, 10 0 24 s-load-b64,
    12 0 64 s-load-b32, 13 0 68 s-load-b32, wait-scalar,
    1 2 v-mov, 1 5 rdna-mix/imm 1 24 vop2, 1 1 rdna-mix/vv 0 37 vop2,
    12 1 v-index-below, 26 wave-mask, 3 2 rdna-mix/imm 1 24 vop2, 11 0 rdna-mix/imm v-mov,
    rdna-mix/mode @ mix-residual = if 12 3 6 0 global-load-b32, wait-loads, then
    rdna-mix/streams @ 0 do
    4 i rdna-mix/imm 13 v-mul-lo, 4 4 rdna-mix/vv 3 37 vop2,
    6 4 4 0 global-load-b32,
    rdna-mix/mode @ mix-gated-mean = if 7 4 6 0 global-load-b32,
    else rdna-mix/mode @ mix-residual = if 7 0 rdna-mix/imm v-mov, 7 7 10 i 4 * global-load-b32,
    else 7 0 rdna-mix/imm v-mov, 7 7 6 i 4 * global-load-b32, then then wait-loads,
    rdna-mix/mode @ mix-weighted-sum <> if 7 7 8 9 10 gate-sigmoid, then
    rdna-mix/mode @ mix-residual = if
    7 244 7 8 vop2, 7 7 12 rdna-fmul, 6 6 7 rdna-fadd, 4 6 8 0 global-store-b32,
    else 6 6 7 rdna-fmul, 11 11 6 rdna-fadd, then
    loop
    rdna-mix/mode @ mix-residual <> if
    rdna-mix/mode @ mix-gated-mean = if
    1e0 rdna-mix/streams @ s>f f/ rdna-mix/scale-bits sf!
    rdna-mix/streams @ 1 = if 7 242 v-mov, else rdna-mix/streams @ 2 = if 7 240 v-mov, else 7 rdna-mix/scale-bits u32-field@ v-literal, then then
    11 11 7 rdna-fmul,
    then 3 11 8 0 global-store-b32,
    then
    26 wave-restore, wait-stores, endpgm, flow-resolve elf-defaults 16 elf-vgprs ! code@ 128 make-code-object ;

\ rdna-mix helper: mix code.
: mix-code
    ( operation streams -- elf bytes ) 2dup mix-select 0 2 ['] mix-code-base prepared-code ;

\ rdna-mix helper: mix layout.
: mix-layout
    ( width -- ) rdna-mix/width ! rdna-mix/shape ;

\ rdna-mix helper: mix buffers.
: mix-buffers
    ( A B injection output -- )
    rdna-mix/y ! rdna-mix/injection ! rdna-mix/b ! rdna-mix/a ! rdna-mix/a @ 0 gpu-bind rdna-mix/b @ 8 gpu-bind rdna-mix/y @ 16 gpu-bind
    rdna-mix/injection @ ?dup if 24 gpu-bind else 24 gpu-unbind then ;

\ rdna-mix helper: mix unbind.
: mix-unbind
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind 24 gpu-unbind ;

\ rdna-mix helper: mix run.
: mix-run
    gpu-argument-bytes 128 <> s" stream mix requires 128-byte arguments" ?err rdna-mix/shape
    rdna-mix/a @ rdna-mix/width @ rdna-mix/streams @ * 4 tensor-byte-product false tensor-buffer-check
    rdna-mix/b @ rdna-mix/mode @ case mix-gated-mean of rdna-mix/width @ rdna-mix/streams @ * endof
    mix-weighted-sum of rdna-mix/streams @ endof mix-residual of rdna-mix/width @ endof endcase
    4 tensor-byte-product false tensor-buffer-check
    rdna-mix/y @ rdna-mix/width @ rdna-mix/mode @ mix-residual = if rdna-mix/streams @ * then 4 tensor-byte-product true tensor-buffer-check
    rdna-mix/b @ rdna-mix/y @ tensor-disjoint
    rdna-mix/mode @ mix-residual = if
    rdna-mix/injection @ rdna-mix/streams @ 4 tensor-byte-product false tensor-buffer-check rdna-mix/injection @ rdna-mix/y @ tensor-disjoint
    rdna-mix/a @ rdna-mix/y @ tensor-overlap? if rdna-mix/a @ gpu-address rdna-mix/y @ gpu-address d= 0= s" unsafe residual alias" ?err then
    else rdna-mix/a @ rdna-mix/y @ tensor-disjoint then
    rdna-mix/width @ 64 rdna-mix/arg l! rdna-mix/width @ 4 * 68 rdna-mix/arg l! rdna-mix/width @ 31 + 32 / 32 * 1 gpu-dispatch ;

