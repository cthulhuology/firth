\ Firth port of rdna35/rdna_nn.f.
\ Reusable strided FP32 rows: copy, stable gates, grouped/head norms.
\ Requires asm/scalar/flow/math/memory/reduce/ELF/HSA/tensor_host.
\ ABI: A/B/Y=0/8/16; K=48,trips=60; Ap/Bp/Yp=64/68/72; epsilon=88.
\ nn copy.
0 constant nn-copy

\ nn sigmoid.
1 constant nn-sigmoid

\ nn softplus.
2 constant nn-softplus

\ nn rms.
3 constant nn-rms

\ nn l2.
4 constant nn-l2

\ Storage for mode.
variable rdna-nn/mode

\ Discard process-local runtime state in saved images.
rdna-nn/mode cell volatile

\ Storage for a.
variable rdna-nn/a

\ Discard process-local runtime state in saved images.
rdna-nn/a cell volatile

\ Storage for b.
variable rdna-nn/b

\ Discard process-local runtime state in saved images.
rdna-nn/b cell volatile

\ Storage for y.
variable rdna-nn/y

\ Discard process-local runtime state in saved images.
rdna-nn/y cell volatile

\ Storage for columns.
variable rdna-nn/columns

\ Discard process-local runtime state in saved images.
rdna-nn/columns cell volatile

\ Storage for rows.
variable rdna-nn/rows

\ Discard process-local runtime state in saved images.
rdna-nn/rows cell volatile

\ Storage for ap.
variable rdna-nn/ap

\ Discard process-local runtime state in saved images.
rdna-nn/ap cell volatile

\ Storage for bp.
variable rdna-nn/bp

\ Discard process-local runtime state in saved images.
rdna-nn/bp cell volatile

\ Storage for yp.
variable rdna-nn/yp

\ Discard process-local runtime state in saved images.
rdna-nn/yp cell volatile

\ Storage for epsilon.
create rdna-nn/epsilon 4 allot
rdna-nn/epsilon here over - volatile

\ rdna-nn helper: arg.
: rdna-nn/arg
    gpu-arguments + ;

\ rdna-nn helper: vv.
: rdna-nn/vv
    256 + ;

\ rdna-nn helper: imm.
: rdna-nn/imm
    128 + ;

\ rdna-nn helper: add,.
: rdna-nn/add,
    37 vop2, ;

\ rdna-nn helper: shr,.
: rdna-nn/shr,
    25 vop2, ;

\ rdna-nn helper: shl,.
: rdna-nn/shl,
    24 vop2, ;

\ rdna-nn helper: mask,.
: rdna-nn/mask,
    12 1 v-index-below, 26 wave-mask, ;

\ rdna-nn helper: restore,.
: rdna-nn/restore,
    26 wave-restore, ;

\ v0 lane; v1 column; v2 row; v3/4/5 A/B/Y byte offsets; v6 value;
\ v7..9 gate scratch/weight; v10 sum; v11 normalization; v13/14 reduction.
\ rdna-nn helper: offsets,.
: rdna-nn/offsets,
    4 2 rdna-nn/imm 1 rdna-nn/shl,
    3 2 rdna-nn/vv 16 v-mul-lo, 3 3 rdna-nn/vv 4 rdna-nn/add,
    5 2 rdna-nn/vv 18 v-mul-lo, 5 5 rdna-nn/vv 4 rdna-nn/add, ;

\ rdna-nn helper: loop start,.
: rdna-nn/loop-start,
    ( -- label ) 1 0 rdna-nn/vv v-mov, 24 15 s-mov, flow-label dup flow-mark ;

\ rdna-nn helper: loop end,.
: rdna-nn/loop-end,
    ( label -- )
    1 32 rdna-nn/imm 1 rdna-nn/add, 24 24 1 rdna-nn/imm s-sub, 24 0 rdna-nn/imm s-cmp-eq, flow-scc0, ;

\ t=exp(-abs(x)) never overflows. Positive sigmoid is 1/(1+t), negative
\ sigmoid is t/(1+t). Scratch v7=t, v8=reciprocal, v9=abs/exp constant.
\ rdna-nn helper: sigmoid,.
: rdna-nn/sigmoid,
    9 $7fffffff v-literal, 7 9 rdna-nn/vv 6 27 vop2,
    7 7 rdna-fnegate, 7 7 9 rdna-exp,
    8 242 7 3 vop2, 8 8 rdna-nn/vv 42 vop1,
    7 7 8 rdna-fmul,
    6 rdna-nn/vv 128 17 vopc, 6 8 rdna-nn/vv 7 1 vop2, ;

\ softplus(x)=max(x,0)+log1p(exp(-abs(x))). For abs(x)>2 use a log1p series
\ instead of log(1+t), retaining negative tails below FP32 ULP(1).
\ rdna-nn helper: softplus,.
: rdna-nn/softplus,
    9 $7fffffff v-literal, 8 9 rdna-nn/vv 6 27 vop2,
    7 8 rdna-fnegate, 7 7 9 rdna-exp,
    9 242 7 3 vop2, 9 9 14 rdna-log,
    \ Horner form of t-t^2/2+...-t^8/8, with t<exp(-2). This avoids
    \ cancellation in 1+t; its omitted relative term is below 1.4e-8.
    14 $be000000 v-literal,
    13 $3e124925 v-literal, 14 14 7 13 false v-fma,
    13 $be2aaaab v-literal, 14 14 7 13 false v-fma,
    13 $3e4ccccd v-literal, 14 14 7 13 false v-fma,
    13 $be800000 v-literal, 14 14 7 13 false v-fma,
    13 $3eaaaaab v-literal, 14 14 7 13 false v-fma,
    13 241 v-mov, 14 14 7 13 false v-fma,
    13 242 v-mov, 14 14 7 13 false v-fma, 14 14 7 rdna-fmul,
    13 244 v-mov, 8 rdna-nn/vv 13 20 vopc,
    7 9 rdna-nn/vv 14 1 vop2,
    6 128 6 16 vop2, 6 6 7 rdna-fadd, ;

\ rdna-nn helper: sum,.
: rdna-nn/sum,
    10 0 rdna-nn/imm v-mov, rdna-nn/loop-start,
    6 0 rdna-nn/imm v-mov, rdna-nn/mask, rdna-nn/offsets, 6 3 4 0 global-load-b32, wait-loads,
    6 6 6 rdna-fmul, rdna-nn/restore, 10 10 6 rdna-fadd,
    rdna-nn/loop-end, 10 13 14 wave-sum,
    rdna-nn/mode @ nn-rms = if
    7 12 v-mov, 7 7 cvt-f32-u32, 7 7 rdna-nn/vv 42 vop1,
    11 10 7 rdna-fmul, 7 22 v-mov, 11 11 7 rdna-fadd, 11 11 rsqrt-f32,
    else
    11 10 rdna-sqrt, 7 22 v-mov, 11 7 rdna-nn/vv 11 16 vop2, 11 11 rdna-nn/vv 42 vop1,
    then ;

\ rdna-nn helper: output,.
: rdna-nn/output,
    rdna-nn/loop-start, rdna-nn/mask, rdna-nn/offsets, 6 3 4 0 global-load-b32,
    rdna-nn/mode @ nn-rms = if
    4 2 rdna-nn/vv 17 v-mul-lo, 9 2 rdna-nn/imm 1 rdna-nn/shl, 4 4 rdna-nn/vv 9 rdna-nn/add,
    7 4 6 0 global-load-b32,
    then wait-loads,
    rdna-nn/mode @ case
    nn-sigmoid of rdna-nn/sigmoid, endof nn-softplus of rdna-nn/softplus, endof
    nn-rms of 6 6 11 rdna-fmul, 6 6 7 rdna-fmul, endof
    nn-l2 of 6 6 11 rdna-fmul, endof
    endcase
    5 6 8 0 global-store-b32, rdna-nn/restore, rdna-nn/loop-end, ;

\ rdna-nn helper: span.
: rdna-nn/span
    {: | l-pitch l-bytes :}
    ( pitch -- n )
    to l-pitch 0 to l-bytes rdna-nn/columns @ 4 tensor-byte-product to l-bytes
    l-pitch 3 and l-pitch l-bytes < or s" NN invalid row pitch" ?err
    rdna-nn/rows @ 1 > if rdna-nn/rows @ 1- l-pitch tensor-byte-product l-bytes + else l-bytes then
    dup $100000000 > s" NN row span exceeds u32" ?err ;

\ rdna-nn helper: alias?.
: rdna-nn/alias?
    ( -- )
    rdna-nn/a @ rdna-nn/y @ tensor-overlap? if
    rdna-nn/a @ gpu-address rdna-nn/y @ gpu-address d= 0= rdna-nn/ap @ rdna-nn/yp @ <> or
    s" NN unsafe input/output alias" ?err then ;

\ Borrow strided rows from a parent; the final row needs only its live bytes.
\ Use offsets 0/head-width*4 and pitch 2*head-width*4 for query/gate halves.
\ rdna-nn helper: nn row view.
: nn-row-view
    {: | l-parent l-offset l-columns l-rows l-pitch l-bytes l-span :}
    ( parent offset K M pitch -- handle )
    to l-pitch to l-rows to l-columns to l-offset to l-parent 0 to l-bytes 0 to l-span
    l-columns 4 tensor-byte-product to l-bytes l-rows tensor-count? drop
    l-pitch 3 and l-pitch l-bytes < or l-offset 3 and or s" invalid NN strided view" ?err
    l-rows 1 > if l-rows 1- l-pitch tensor-byte-product l-bytes + else l-bytes then to l-span
    l-span $100000000 > s" NN view span exceeds u32" ?err
    l-parent l-offset l-span gpu-view ;

\ Select the policy corresponding to an already loaded/cached matching ELF.
\ rdna-nn helper: nn select.
: nn-select
    ( operation -- ) dup 0 5 within 0= s" invalid NN operation" ?err rdna-nn/mode ! ;

\ rdna-nn helper: nn code base.
: nn-code-base
    ( operation -- elf n )
    nn-select reset-code flow-reset
    2 3 v-mov,
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64,
    12 0 48 s-load-b32, 15 0 60 s-load-b32,
    16 0 64 s-load-b32, 17 0 68 s-load-b32, 18 0 72 s-load-b32,
    22 0 88 s-load-b32, wait-scalar,
    rdna-nn/mode @ nn-rms >= if rdna-nn/sum, then rdna-nn/output,
    wait-stores, endpgm, flow-resolve elf-defaults 16 elf-vgprs !
    true elf-workgroup-y ! code@ 128 make-code-object ;

\ rdna-nn helper: nn code.
: nn-code
    ( operation -- elf bytes ) dup nn-select 0 0 1 ['] nn-code-base prepared-code ;

\ Rows may be heads, groups or tokens. RMS weights use bp=0 for a shared
\ gamma vector, or a full row stride for per-group gamma. B is unused otherwise.
\ rdna-nn helper: nn layout.
: nn-layout
    ( K M input-pitch gamma-pitch output-pitch -- ) ( F: eps -- )
    rdna-nn/yp ! rdna-nn/bp ! rdna-nn/ap ! rdna-nn/rows ! rdna-nn/columns ! rdna-nn/epsilon sf! ;

\ rdna-nn helper: nn buffers.
: nn-buffers
    ( input gamma output -- )
    rdna-nn/y ! rdna-nn/b ! rdna-nn/a ! rdna-nn/a @ 0 gpu-bind rdna-nn/y @ 16 gpu-bind
    rdna-nn/b @ ?dup if 8 gpu-bind else 8 gpu-unbind then ;

\ rdna-nn helper: nn unbind.
: nn-unbind
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind ;

\ rdna-nn helper: nn run.
: nn-run
    gpu-argument-bytes 128 <> s" NN needs 128-byte arguments" ?err
    rdna-nn/columns @ tensor-count? drop rdna-nn/rows @ tensor-count? drop
    rdna-nn/a @ rdna-nn/ap @ rdna-nn/span false tensor-buffer-check rdna-nn/y @ rdna-nn/yp @ rdna-nn/span true tensor-buffer-check rdna-nn/alias?
    rdna-nn/mode @ nn-rms >= if rdna-nn/epsilon u32-field@ tensor-positive-f32? 0= s" NN epsilon must be positive normal" ?err then
    rdna-nn/mode @ nn-rms = if
    rdna-nn/b @ rdna-nn/bp @ if rdna-nn/bp @ rdna-nn/span else rdna-nn/columns @ 4 tensor-byte-product then false tensor-buffer-check
    rdna-nn/b @ rdna-nn/y @ tensor-disjoint
    then
    rdna-nn/columns @ 48 rdna-nn/arg l! rdna-nn/columns @ 31 + 32 / 60 rdna-nn/arg l!
    rdna-nn/ap @ 64 rdna-nn/arg l! rdna-nn/bp @ 68 rdna-nn/arg l! rdna-nn/yp @ 72 rdna-nn/arg l! rdna-nn/epsilon u32-field@ 88 rdna-nn/arg l!
    32 rdna-nn/rows @ gpu-dispatch ;

