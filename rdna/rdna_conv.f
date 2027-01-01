\ Firth port of rdna35/rdna_conv.f.
\ Serial-token depthwise causal convolution; dilation/history stay on the GPU.
\ Weight layout [taps,channels], history [hist,channels], oldest first.
\ Requires asm/scalar/flow/math/memory/ELF/HSA/tensor_host/gates.
\ Storage for channels.
variable rdna-conv/channels

\ Discard process-local runtime state in saved images.
rdna-conv/channels cell volatile

\ Storage for taps.
variable rdna-conv/taps

\ Discard process-local runtime state in saved images.
rdna-conv/taps cell volatile

\ Storage for dilation.
variable rdna-conv/dilation

\ Discard process-local runtime state in saved images.
rdna-conv/dilation cell volatile

\ Storage for history length.
variable rdna-conv/history-length

\ Discard process-local runtime state in saved images.
rdna-conv/history-length cell volatile

\ Storage for input.
variable rdna-conv/input

\ Discard process-local runtime state in saved images.
rdna-conv/input cell volatile

\ Storage for weights.
variable rdna-conv/weights

\ Discard process-local runtime state in saved images.
rdna-conv/weights cell volatile

\ Storage for state.
variable rdna-conv/state

\ Discard process-local runtime state in saved images.
rdna-conv/state cell volatile

\ Storage for output.
variable rdna-conv/output

\ Discard process-local runtime state in saved images.
rdna-conv/output cell volatile

\ Storage for silu.
variable rdna-conv/silu

\ Discard process-local runtime state in saved images.
rdna-conv/silu cell volatile

\ rdna-conv helper: arg.
: rdna-conv/arg
    gpu-arguments + ;

\ rdna-conv helper: constant,.
: rdna-conv/constant,
    ( target value -- ) dup 0 65 within if 128 + v-mov, else v-literal, then ;

\ rdna-conv helper: vv.
: rdna-conv/vv
    256 + ;

\ rdna-conv helper: imm.
: rdna-conv/imm
    128 + ;

\ rdna-conv helper: shape.
: rdna-conv/shape
    rdna-conv/channels @ tensor-count? drop
    rdna-conv/taps @ 2 9 within rdna-conv/dilation @ 1 9 within and 0= s" unsupported convolution shape" ?err
    rdna-conv/taps @ 1- rdna-conv/dilation @ * dup 32 > s" convolution history exceeds 32 taps" ?err rdna-conv/history-length ! ;

\ Compile-time taps/dilation specialize the unrolled history shift. K=4,D=1
\ handles GDN; K=4,D=3 handles PLE. v20..51 hold this channel's old history.
\ v1 channel, v3 input bytes, v4 weight bytes, v5 history bytes, v6 current,
\ v7 weight, v8 sum, v9..12 gate scratch. Only valid channels touch memory.
\ rdna-conv helper: conv select.
: conv-select
    ( taps dilation silu? -- ) rdna-conv/silu ! rdna-conv/dilation ! rdna-conv/taps ! 1 rdna-conv/channels ! rdna-conv/shape ;

\ rdna-conv helper: conv code.
: conv-code
    ( taps dilation silu? -- elf bytes )
    conv-select reset-code flow-reset
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64, 10 0 24 s-load-b64,
    12 0 64 s-load-b32, wait-scalar,
    1 2 v-mov, 1 5 rdna-conv/imm 1 24 vop2, 1 1 rdna-conv/vv 0 37 vop2,
    12 1 v-index-below, 26 wave-mask,
    3 2 rdna-conv/imm 1 24 vop2,
    4 rdna-conv/taps @ 4 * rdna-conv/constant, 4 4 rdna-conv/vv 1 rdna-conv/vv v-mul-lo,
    5 rdna-conv/history-length @ 4 * rdna-conv/constant, 5 5 rdna-conv/vv 1 rdna-conv/vv v-mul-lo,
    6 3 4 0 global-load-b32,
    rdna-conv/history-length @ 0 do i 20 + 5 8 i 4 * global-load-b32, loop
    wait-loads, 8 0 rdna-conv/imm v-mov,
    rdna-conv/taps @ 0 do 7 4 6 i 4 * global-load-b32, wait-loads,
    8 i rdna-conv/taps @ 1- = if 6 else i rdna-conv/dilation @ * 20 + then 7 8 false v-fma,
    loop
    rdna-conv/silu @ if 11 8 rdna-conv/vv v-mov, 8 8 7 9 10 gate-sigmoid, 8 8 11 rdna-fmul, then
    3 8 10 0 global-store-b32,
    rdna-conv/history-length @ 1- 0 ?do 5 i 21 + 8 i 4 * global-store-b32, loop
    5 6 8 rdna-conv/history-length @ 1- 4 * global-store-b32,
    26 wave-restore, wait-stores, endpgm, flow-resolve
    elf-defaults 56 elf-vgprs ! code@ 128 make-code-object ;

\ rdna-conv helper: conv layout.
: conv-layout
    ( channel-count -- ) rdna-conv/channels ! rdna-conv/shape ;

\ rdna-conv helper: conv buffers.
: conv-buffers
    ( input weights history output -- )
    rdna-conv/output ! rdna-conv/state ! rdna-conv/weights ! rdna-conv/input !
    rdna-conv/input @ 0 gpu-bind rdna-conv/weights @ 8 gpu-bind rdna-conv/state @ 16 gpu-bind rdna-conv/output @ 24 gpu-bind ;

\ rdna-conv helper: conv unbind.
: conv-unbind
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind 24 gpu-unbind ;

\ rdna-conv helper: conv run.
: conv-run
    gpu-argument-bytes 128 <> s" convolution requires 128-byte arguments" ?err rdna-conv/shape
    rdna-conv/input @ rdna-conv/channels @ 4 tensor-byte-product false tensor-buffer-check
    rdna-conv/weights @ rdna-conv/channels @ rdna-conv/taps @ 4 * tensor-byte-product false tensor-buffer-check
    rdna-conv/state @ rdna-conv/channels @ rdna-conv/history-length @ 4 * tensor-byte-product true tensor-buffer-check
    rdna-conv/output @ rdna-conv/channels @ 4 tensor-byte-product true tensor-buffer-check
    rdna-conv/input @ rdna-conv/state @ tensor-disjoint rdna-conv/weights @ rdna-conv/state @ tensor-disjoint
    rdna-conv/input @ rdna-conv/output @ tensor-disjoint rdna-conv/weights @ rdna-conv/output @ tensor-disjoint rdna-conv/state @ rdna-conv/output @ tensor-disjoint
    rdna-conv/channels @ 64 rdna-conv/arg l! rdna-conv/channels @ 31 + 32 / 32 * 1 gpu-dispatch ;

