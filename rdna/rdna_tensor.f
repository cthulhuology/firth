\ Firth port of rdna35/rdna_tensor.f.
\ FP32-output tensors: M1 primitives, M2 products, M3 binary/SwiGLU kernels.
\ Load asm/scalar/flow/math/memory/reduce/ELF/HSA.
\ Independent of Haiku/GLSL/GGUF. Serial wave32 context; 128-byte tensor ABI v1.
\ tensor abi version.
1 constant tensor-abi-version

\ tensor abi bytes.
128 constant tensor-abi-bytes

\ tensor copy.
0 constant tensor-copy

\ tensor f16.
1 constant tensor-f16

\ tensor bf16.
2 constant tensor-bf16

\ tensor i8.
3 constant tensor-i8

\ tensor u8.
4 constant tensor-u8

\ tensor i16.
5 constant tensor-i16

\ tensor u16.
6 constant tensor-u16

\ tensor i32.
7 constant tensor-i32

\ tensor u32.
8 constant tensor-u32

\ tensor relu.
9 constant tensor-relu

\ tensor silu.
10 constant tensor-silu

\ tensor q8.
11 constant tensor-q8

\ tensor gather.
12 constant tensor-gather

\ tensor rmsnorm.
13 constant tensor-rmsnorm

\ tensor softmax.
14 constant tensor-softmax

\ tensor gemv f32.
15 constant tensor-gemv-f32

\ tensor gemv f16.
16 constant tensor-gemv-f16

\ tensor gemv bf16.
17 constant tensor-gemv-bf16

\ tensor gemv q8.
18 constant tensor-gemv-q8

\ tensor tiled f32.
19 constant tensor-tiled-f32

\ tensor tiled f16.
20 constant tensor-tiled-f16

\ tensor tiled bf16.
21 constant tensor-tiled-bf16

\ tensor tiled q8.
22 constant tensor-tiled-q8

\ tensor add.
23 constant tensor-add

\ tensor multiply.
24 constant tensor-multiply

\ tensor swiglu.
25 constant tensor-swiglu

\ arg input a.
\ Tensor ABI offsets in BYTES. Keep host validation and SGPR loads on the
\ same definitions so changing the layout cannot silently change just one side.
0 constant rdna-tensor/arg-input-a

\ arg input b.
8 constant rdna-tensor/arg-input-b

\ arg output.
16 constant rdna-tensor/arg-output

\ arg columns.
48 constant rdna-tensor/arg-columns

\ arg rows.
52 constant rdna-tensor/arg-rows

\ arg source rows.
56 constant rdna-tensor/arg-source-rows

\ arg loop trips.
60 constant rdna-tensor/arg-loop-trips

\ arg input pitch.
64 constant rdna-tensor/arg-input-pitch

\ arg output pitch.
72 constant rdna-tensor/arg-output-pitch

\ arg epsilon.
88 constant rdna-tensor/arg-epsilon

\ arg vector count.
\ M2 extends previously ignored slots; existing M1 field meanings stay intact.
96 constant rdna-tensor/arg-vector-count

\ arg vector pitch.
100 constant rdna-tensor/arg-vector-pitch

\ u8 bytes.
\ Storage/layout constants (byte counts, not instruction source encodings).
1 constant rdna-tensor/u8-bytes

\ u16 bytes.
2 constant rdna-tensor/u16-bytes

\ f32 bytes.
4 constant rdna-tensor/f32-bytes

\ u32 bytes.
4 constant rdna-tensor/u32-bytes

\ q8 block elements.
32 constant rdna-tensor/q8-block-elements

\ q8 block bytes.
34 constant rdna-tensor/q8-block-bytes

\ wave lanes.
32 constant rdna-tensor/wave-lanes

\ wave lane shift.
5 constant rdna-tensor/wave-lane-shift

\ tensor vgpr count.
16 constant rdna-tensor/tensor-vgpr-count

\ #tensor operations.
tensor-swiglu 1+ constant rdna-tensor/#tensor-operations

\ max u32 offset.
$ffffffff constant rdna-tensor/max-u32-offset

\ max u32 span.
$100000000 constant rdna-tensor/max-u32-span

\ f32 sign mask.
\ IEEE-754 FP32 fields used to validate epsilon without touching the host
\ floating stack. Positive normal values have nonzero/non-all-ones exponents.
$80000000 constant rdna-tensor/f32-sign-mask

\ f32 magnitude mask.
$7fffffff constant rdna-tensor/f32-magnitude-mask

\ f32 exponent mask.
$7f800000 constant rdna-tensor/f32-exponent-mask

\ f32 smallest normal.
$00800000 constant rdna-tensor/f32-smallest-normal

\ s arg base.
\ Fixed ABI registers used by the prologue and typed input-load helpers.
\ An SGPR base denotes a PAIR when passed to a b64/GLOBAL instruction.
0 constant rdna-tensor/s-arg-base

\ s group x.
2 constant rdna-tensor/s-group-x

\ s group y.
3 constant rdna-tensor/s-group-y

\ s input a.
4 constant rdna-tensor/s-input-a

\ s input b.
6 constant rdna-tensor/s-input-b

\ s output.
8 constant rdna-tensor/s-output

\ s group column.
10 constant rdna-tensor/s-group-column

\ s row index.
11 constant rdna-tensor/s-row-index

\ s column count.
12 constant rdna-tensor/s-column-count

\ s row count.
13 constant rdna-tensor/s-row-count

\ s source row count.
14 constant rdna-tensor/s-source-row-count

\ s loop trips.
15 constant rdna-tensor/s-loop-trips

\ s input pitch.
16 constant rdna-tensor/s-input-pitch

\ s output pitch.
18 constant rdna-tensor/s-output-pitch

\ s vector count.
19 constant rdna-tensor/s-vector-count

\ s vector pitch.
20 constant rdna-tensor/s-vector-pitch

\ s epsilon.
22 constant rdna-tensor/s-epsilon

\ v lane.
0 constant rdna-tensor/v-lane

\ v column.
1 constant rdna-tensor/v-column

\ v row.
2 constant rdna-tensor/v-row

\ v input offset.
3 constant rdna-tensor/v-input-offset

\ v vector offset.
4 constant rdna-tensor/v-vector-offset

\ v value.
6 constant rdna-tensor/v-value

\ v vector value.
7 constant rdna-tensor/v-vector-value

\ v dot sum.
10 constant rdna-tensor/v-dot-sum

\ v vector index.
12 constant rdna-tensor/v-vector-index

\ v exchange index.
13 constant rdna-tensor/v-exchange-index

\ v exchange value.
14 constant rdna-tensor/v-exchange-value

\ v output offset.
5 constant rdna-tensor/v-output-offset

\ v address work.
9 constant rdna-tensor/v-address-work

\ s saved exec.
26 constant rdna-tensor/s-saved-exec

\ Scalar source codes 128..192 encode inline integers 0..64, independently
\ of plain SGPR numbers. These helpers only request values in that range.
\ rdna-tensor helper: inline int.
: rdna-tensor/inline-int
    ( value -- source-code ) 128 + ;

\ Vector operands in a nine-bit source field use VGPR number + 256.
\ rdna-tensor helper: vgpr source.
: rdna-tensor/vgpr-source
    ( vgpr -- source-code ) 256 + ;

\ FP32 indices become byte offsets by shifting left log2(4)=2 bits.
\ rdna-tensor helper: fp32 offset,.
: rdna-tensor/fp32-offset,
    {: | l-target l-index :}
    ( target-vgpr index-vgpr -- )
    to l-index to l-target l-target 2 rdna-tensor/inline-int l-index 24 vop2, ;

\ V_ADD_NC_U32: unsigned vector index addition without carry/VCC changes.
\ rdna-tensor helper: v add index,.
: rdna-tensor/v-add-index,
    ( dst src0 src1-vgpr -- ) 37 vop2, ;

\ Storage for operation.
variable rdna-tensor/operation

\ Discard process-local runtime state in saved images.
rdna-tensor/operation cell volatile

\ Storage for input a.
variable rdna-tensor/input-a

\ Discard process-local runtime state in saved images.
rdna-tensor/input-a cell volatile

\ Storage for input b.
variable rdna-tensor/input-b

\ Discard process-local runtime state in saved images.
rdna-tensor/input-b cell volatile

\ Storage for output.
variable rdna-tensor/output

\ Discard process-local runtime state in saved images.
rdna-tensor/output cell volatile

\ rdna-tensor helper: args.
: rdna-tensor/args
    gpu-argument-bytes tensor-abi-bytes <> s" tensor ABI requires 128-byte args" ?err gpu-arguments ;

\ rdna-tensor helper: field.
: rdna-tensor/field
    rdna-tensor/args + u32-field@ ;

\ rdna-tensor helper: u32?.
: rdna-tensor/u32?
    dup 0< over rdna-tensor/max-u32-offset > or s" tensor field exceeds u32" ?err ;

\ Host-side layout queries; values are unsigned 32-bit ABI fields.
\ rdna-tensor helper: column count.
: rdna-tensor/column-count
    ( -- n ) rdna-tensor/arg-columns rdna-tensor/field ;

\ rdna-tensor helper: row count.
: rdna-tensor/row-count
    ( -- n ) rdna-tensor/arg-rows rdna-tensor/field ;

\ rdna-tensor helper: gather row count.
: rdna-tensor/gather-row-count
    ( -- n ) rdna-tensor/arg-source-rows rdna-tensor/field ;

\ rdna-tensor helper: input pitch.
: rdna-tensor/input-pitch
    ( -- bytes ) rdna-tensor/arg-input-pitch rdna-tensor/field ;

\ rdna-tensor helper: output pitch.
: rdna-tensor/output-pitch
    ( -- bytes ) rdna-tensor/arg-output-pitch rdna-tensor/field ;

\ rdna-tensor helper: vector count.
: rdna-tensor/vector-count
    ( -- n ) rdna-tensor/arg-vector-count rdna-tensor/field ;

\ rdna-tensor helper: vector pitch.
: rdna-tensor/vector-pitch
    ( -- bytes ) rdna-tensor/arg-vector-pitch rdna-tensor/field ;

\ Tiled operation kinds share the M2 shape/alias/typed-load contract.
\ rdna-tensor helper: binary?.
: rdna-tensor/binary?
    ( -- flag ) rdna-tensor/operation @ tensor-add tensor-swiglu 1+ within ;

\ rdna-tensor helper: tiled?.
: rdna-tensor/tiled?
    ( -- flag ) rdna-tensor/operation @ tensor-tiled-f32 tensor-tiled-q8 1+ within ;

\ M2 products use A=W[M,K], B=X[N,K], output=Y[N,M]. N=1 is GEMV;
\ N>1 is a batch of vectors, equivalent to X * transpose(W).
\ rdna-tensor helper: gemv?.
: rdna-tensor/gemv?
    ( -- flag )
    rdna-tensor/tiled? if true exit then
    rdna-tensor/operation @ case
    tensor-gemv-f32 of true endof tensor-gemv-f16 of true endof
    tensor-gemv-bf16 of true endof tensor-gemv-q8 of true endof
    false swap
    endcase ;

\ Quantized row storage is shared by standalone dequantization and fused GEMV.
\ rdna-tensor helper: q8 input?.
: rdna-tensor/q8-input?
    ( -- flag )
    rdna-tensor/operation @ tensor-q8 = rdna-tensor/operation @ tensor-gemv-q8 = or
    rdna-tensor/operation @ tensor-tiled-q8 = or ;

\ Classify by named operations, rather than depending on enum ordering.
\ rdna-tensor helper: row reduction?.
: rdna-tensor/row-reduction?
    ( -- flag )
    rdna-tensor/operation @ tensor-rmsnorm = rdna-tensor/operation @ tensor-softmax = or ;

\ Input bytes per scalar: 8-bit integers use 1 byte, 16-bit formats use
\ 2 bytes, and the remaining FP32/I32/U32 operations use 4 bytes.
\ Q8_0 is block-packed: row-bytes and tensor-run handle its size/alignment
\ separately rather than treating this scalar-width default as its layout.
\ rdna-tensor helper: width.
: rdna-tensor/width
    ( -- bytes ) rdna-tensor/operation @ case
    tensor-tiled-f16 of rdna-tensor/u16-bytes endof
    tensor-tiled-bf16 of rdna-tensor/u16-bytes endof
    tensor-f16 of rdna-tensor/u16-bytes endof
    tensor-gemv-f16 of rdna-tensor/u16-bytes endof
    tensor-gemv-bf16 of rdna-tensor/u16-bytes endof
    tensor-bf16 of rdna-tensor/u16-bytes endof
    tensor-i8 of rdna-tensor/u8-bytes endof
    tensor-u8 of rdna-tensor/u8-bytes endof
    tensor-i16 of rdna-tensor/u16-bytes endof
    tensor-u16 of rdna-tensor/u16-bytes endof
    rdna-tensor/f32-bytes swap endcase ;

\ Q8_0 stores one F16 scale plus 32 signed bytes per block. Other inputs
\ have a fixed scalar width. Called after the whole-block check for Q8_0.
\ rdna-tensor helper: row bytes.
: rdna-tensor/row-bytes
    ( -- bytes )
    rdna-tensor/column-count rdna-tensor/q8-input? if
    rdna-tensor/q8-block-elements / rdna-tensor/q8-block-bytes *
    else rdna-tensor/width * then ;

\ Packed Q8_0 needs two-byte scale alignment, not the scalar default of four.
\ rdna-tensor helper: input alignment.
: rdna-tensor/input-alignment
    ( -- bytes )
    rdna-tensor/q8-input? if rdna-tensor/u16-bytes else rdna-tensor/width then ;

\ Gather reads a different number of source rows from the output row count.
\ rdna-tensor helper: source row count.
: rdna-tensor/source-row-count
    ( -- n )
    rdna-tensor/operation @ tensor-gather = if rdna-tensor/gather-row-count else rdna-tensor/row-count then ;

\ Compute a checked byte span; pitched rows must not overlap. For one row
\ the pitch is unused. Bound the last accessed byte before device narrowing.
\ rdna-tensor helper: span.
: rdna-tensor/span
    {: | l-bytes l-rows l-pitch :}
    ( rowbytes rows pitch -- bytes )
    to l-pitch to l-rows to l-bytes
    l-bytes rdna-tensor/max-u32-span > s" tensor row exceeds u32 offsets" ?err
    l-rows 1 > if l-pitch l-bytes < s" tensor rows overlap" ?err
    l-rows 1- rdna-tensor/max-u32-offset l-pitch / > s" tensor row offset exceeds u32" ?err
    l-rows 1- l-pitch * l-bytes + else l-bytes then
    dup rdna-tensor/max-u32-span > s" tensor span exceeds u32 offsets" ?err ;

\ rdna-tensor helper: check buffer.
: rdna-tensor/check-buffer
    {: | l-handle l-bytes l-alignment l-writable :}
    ( handle bytes alignment writable? -- )
    to l-writable to l-alignment to l-bytes to l-handle
    l-handle gpu-access l-writable if 2 else 1 then and 0= s" tensor buffer access mismatch" ?err
    l-handle gpu-address l-bytes over > s" tensor buffer too small" ?err
    drop l-alignment 1- and s" tensor base alignment mismatch" ?err ;

\ rdna-tensor helper: alias ranges.
: rdna-tensor/alias-ranges
    {: | l-a l-an l-b l-bn l-exact :}
    ( a an b bn exact -- )
    to l-exact to l-bn to l-b to l-an to l-a
    l-a l-b = l-exact and if exit then
    l-a l-b l-bn + u< l-b l-a l-an + u< and s" tensor input/output overlap" ?err ;

\ rdna-tensor helper: no alias.
: rdna-tensor/no-alias
    {: | l-source l-dest l-exact :}
    ( source dest exact-ok? -- )
    to l-exact to l-dest to l-source
    l-source gpu-address l-dest gpu-address l-exact rdna-tensor/alias-ranges ;

\ Reading raw operands below: 128+n encodes inline integer n, 256+n encodes
\ source VGPR vn. Thus 130=integer 2, 133=integer 5, 159=integer 31,
\ 162=integer 34; 259=v3, 263=v7, 265=v9, 266=v10, 268=v12.
\ Source 242 is FP32 1.0. Plain SGPR/VGPR operand positions use register numbers
\ directly; e.g. a GLOBAL base 4 means s[4:5], not v4 or address 4.
\
\ Code ledger: s0:1=args; s2/3=group X/Y; s4:5=A s6:7=B s8:9=out;
\ s10=X*32,s11=Y,s12=cols,s13=rows,s14=source rows,s15=loop trips;
\ s16/18=row pitches,s19=M2 batch count,s20=M2 vector pitch,
\ s22=epsilon,s24=counter,s26/27=EXEC saves.
\ v0=local lane,v1=column,v2=row,v3..5=offsets,v6/7=data,v8=factor,
\ v9=scratch,v10=reduction,v11=row max,v12=gather index/M2 batch,v13/14=exchange,
\ v15=Q8_0 scale. 16 VGPRs, no scratch or LDS allocation.
\ Intersect EXEC with (v1 column < s12 columns), saving incoming EXEC in s26.
\ Called after initializing any neutral tail values while all lanes are active.
\ rdna-tensor helper: col mask,.
: rdna-tensor/col-mask,
    ( -- ) 12 1 v-index-below, 26 wave-mask, ;

\ Recover incoming EXEC from s26, including lanes excluded by a column tail.
\ rdna-tensor helper: restore,.
: rdna-tensor/restore,
    ( -- ) 26 wave-restore, ;

\ v5 = output byte offset = column*4 + row*s18 output pitch.
\ v9 is address scratch; v3 input offset, v6 data and row factors are preserved.
\ rdna-tensor helper: out offset,.
: rdna-tensor/out-offset,
    ( -- )
    5 130 1 24 vop2, 9 258 18 v-mul-lo, 5 261 9 rdna-tensor/v-add-index, ;

\ v3 = input byte offset = column*width + row*s16 input pitch; clobbers v9.
\ rdna-tensor helper: input offset,.
: rdna-tensor/input-offset,
    ( -- )
    3 257 128 rdna-tensor/width + v-mul-lo, 9 258 16 v-mul-lo, 3 259 9 rdna-tensor/v-add-index, ;

\ Start an FP32 A load into v6 under the caller's EXEC mask. The caller must
\ wait-loads, before using v6; it may compute independent output offsets first.
\ rdna-tensor helper: fp32 load,.
: rdna-tensor/fp32-load,
    ( -- ) rdna-tensor/input-offset, 6 3 4 0 global-load-b32, ;

\ Begin a row pass: v1=local lane ID, s24=s15 loop trips. Return its code label
\ on the HOST stack. Each lane will visit lane, lane+32, lane+64, ... columns.
\ rdna-tensor helper: loop begin,.
: rdna-tensor/loop-begin,
    ( -- label )
    1 256 v-mov, 24 15 s-mov, flow-label dup flow-mark ;

\ Advance v1 by 32, decrement uniform s24 and branch back if trips remain.
\ EXEC must already be restored; v8 row factor and v11 row max stay live.
\ rdna-tensor helper: loop end,.
: rdna-tensor/loop-end,
    ( label -- )
    1 160 1 rdna-tensor/v-add-index, 24 24 129 s-sub, 24 128 s-cmp-eq, flow-scc0, ;

\ All ordinary typed inputs use the same register/address tuple:
\ v-value receives A[s-input-a + v-input-offset + 0]. The load execution
\ token runs on the HOST compiler and emits an instruction; it is no GPU call.
\ rdna-tensor helper: load a value,.
: rdna-tensor/load-a-value,
    {: | l-load :}
    ( load-emitter-xt -- )
    to l-load
    rdna-tensor/v-value rdna-tensor/v-input-offset rdna-tensor/s-input-a 0 l-load execute wait-loads, ;

\ Conversion is in-place in v-value, after the preceding VMEM wait.
\ rdna-tensor helper: convert value,.
: rdna-tensor/convert-value,
    {: | l-convert :}
    ( conversion-emitter-xt -- )
    to l-convert rdna-tensor/v-value rdna-tensor/v-value l-convert execute ;

\ Pair a typed load with its FP32 conversion without repeating registers,
\ base/offset fields or the required load-completion wait in every CASE arm.
\ rdna-tensor helper: load converted value,.
: rdna-tensor/load-converted-value,
    {: | l-load l-convert :}
    ( load-emitter-xt conversion-emitter-xt -- )
    to l-convert to l-load l-load rdna-tensor/load-a-value, l-convert rdna-tensor/convert-value, ;

\ Emit one scalar A load selected by the public tensor operation. Signed
\ byte/halfword loads sign-extend before I32 conversion; unsigned loads use U32.
\ FP32 operations only load their already-encoded value and need no conversion.
\ rdna-tensor helper: emit value,.
: rdna-tensor/emit-value,
    ( -- )
    rdna-tensor/operation @ case
    tensor-tiled-f16 of ['] global-load-u16, ['] cvt-f32-f16, rdna-tensor/load-converted-value, endof
    tensor-tiled-bf16 of ['] global-load-u16, ['] cvt-f32-bf16, rdna-tensor/load-converted-value, endof
    tensor-f16 of ['] global-load-u16, ['] cvt-f32-f16, rdna-tensor/load-converted-value, endof
    tensor-gemv-f16 of ['] global-load-u16, ['] cvt-f32-f16, rdna-tensor/load-converted-value, endof
    tensor-gemv-bf16 of ['] global-load-u16, ['] cvt-f32-bf16, rdna-tensor/load-converted-value, endof
    tensor-bf16 of ['] global-load-u16, ['] cvt-f32-bf16, rdna-tensor/load-converted-value, endof
    tensor-i8 of ['] global-load-i8, ['] cvt-f32-i32, rdna-tensor/load-converted-value, endof
    tensor-u8 of ['] global-load-u8, ['] cvt-f32-u32, rdna-tensor/load-converted-value, endof
    tensor-i16 of ['] global-load-i16, ['] cvt-f32-i32, rdna-tensor/load-converted-value, endof
    tensor-u16 of ['] global-load-u16, ['] cvt-f32-u32, rdna-tensor/load-converted-value, endof
    tensor-i32 of ['] global-load-b32, ['] cvt-f32-i32, rdna-tensor/load-converted-value, endof
    tensor-u32 of ['] global-load-b32, ['] cvt-f32-u32, rdna-tensor/load-converted-value, endof
    ['] global-load-b32, rdna-tensor/load-a-value,
    endcase ;

\ Dequantize A[row,column] into v6 FP32; caller has masked invalid columns.
\ Live in: v1=column, v2=row, s[4:5]=A base, s16=A row pitch.
\ Preserve v5 output offset. Scratch: v3=block offset, v9=byte address,
\ v15=scale. Each Q8_0 block is [F16 scale:2 bytes][signed quants:32 bytes].
\ rdna-tensor helper: q8 value,.
: rdna-tensor/q8-value,
    ( -- )
    \ v3 = floor(column/32) * 34: byte offset of this column's block in its row.
    3 133 1 25 vop2,
    3 259 162 v-mul-lo,
    \ Add the row byte offset. v3 now addresses the block's F16 scale.
    9 258 16 v-mul-lo,
    3 259 9 rdna-tensor/v-add-index,
    \ v9 = block offset + (column & 31). The load's immediate +2 skips scale.
    9 159 1 27 vop2,
    9 265 3 rdna-tensor/v-add-index,
    \ v15 gets scale bits; v6 gets the selected int8 sign-extended to int32.
    15 3 4 0 global-load-u16,
    6 9 4 2 global-load-i8,
    wait-loads,
    \ Convert both values, then v6 = FP32(quant) * FP32(scale).
    15 15 cvt-f32-f16,
    6 6 cvt-f32-i32,
    6 6 15 rdna-fmul, ;

\ Emit the pointwise output pass for copy/conversion/Q8/gather/activation.
\ Live in: v1=column, v2=row; row validity was checked by the uniform prologue.
\ v5 holds the output offset throughout all data/activation work; v6 holds the
\ result. v3/v4/v9/v12/v15 are scratch depending on the selected operation.
\ rdna-tensor helper: elementwise,.
: rdna-tensor/elementwise,
    ( -- )
    \ Save full incoming EXEC in s26; only valid columns may load or store.
    rdna-tensor/col-mask, rdna-tensor/out-offset,
    rdna-tensor/operation @ tensor-q8 = if rdna-tensor/q8-value, else
    rdna-tensor/operation @ tensor-gather = if
    \ B is a U32 row-index vector: v4=row*4; v12=B[row].
    \ s[6:7] is B's base, distinct from the v6 result register.
    4 130 2 24 vop2,
    12 4 6 0 global-load-b32,
    wait-loads,
    \ Intersect the column mask with (v12 source index < s14 source rows).
    \ s27 receives the old column mask; s26 still holds original full EXEC.
    14 12 v-index-below,
    27 wave-mask,
    \ v3 = selected source row*s16 + column*4; then v6=A[selected,column].
    \ v9 is scratch, and v5 output offset survives these address calculations.
    3 268 16 v-mul-lo,
    9 130 1 24 vop2,
    3 259 9 rdna-tensor/v-add-index,
    6 3 4 0 global-load-b32,
    wait-loads,
    else
    \ Ordinary typed input: v3 addresses A[row,column]; load/convert into v6.
    rdna-tensor/input-offset, rdna-tensor/emit-value,
    then then
    \ Binary M3 operations share the M1 matrix shape; B has its own row pitch
    \ in arg-vector-pitch. Preserve B in v8 while SiLU uses v7/v9 as scratch.
    rdna-tensor/binary? if
    4 130 1 24 vop2, 9 258 20 v-mul-lo, 4 260 9 rdna-tensor/v-add-index,
    8 4 6 0 global-load-b32, wait-loads,
    then
    rdna-tensor/operation @ tensor-add = if 6 6 8 rdna-fadd, then
    rdna-tensor/operation @ tensor-multiply = if 6 6 8 rdna-fmul, then
    \ ReLU replaces v6 with max(0.0,v6); source 128 encodes inline integer zero.
    rdna-tensor/operation @ tensor-relu = if 6 128 6 16 vop2, then
    rdna-tensor/operation @ tensor-silu = rdna-tensor/operation @ tensor-swiglu = or if
    \ Preserve original x in v6. v7=exp(-x); rdna-exp, clobbers scratch v9.
    7 6 rdna-fnegate,
    7 7 9 rdna-exp,
    \ v7=1+exp(-x), then reciprocal; v6=x*v7 gives SiLU(x).
    7 242 7 3 vop2,
    7 263 42 vop1,
    6 6 7 rdna-fmul,
    then
    rdna-tensor/operation @ tensor-swiglu = if 6 6 8 rdna-fmul, then
    \ Store v6 at s[8:9] (output base) + v5 (byte offset), under the current mask.
    \ Restoring s26 undoes BOTH gather/column masks; s27 needs no separate restore.
    \ Store completion is drained by the common tensor-object epilogue.
    5 6 8 0 global-store-b32,
    rdna-tensor/restore, ;

\ Softmax pass 1: reduce the row maximum and leave it replicated in v11.
\ v10 is each lane's running max; v6 is the current input, v3/v9 address
\ scratch. v13/v14 are exchange scratch. Preserve v0 lane ID and v2 row ID.
\ rdna-tensor helper: max pass,.
: rdna-tensor/max-pass,
    ( -- )
    10 $ff800000 v-literal,
    \ v10=-INF, the maximum's neutral value.
    rdna-tensor/loop-begin,
    \ v1=lane; s24=trips; host stack keeps label.
    \ Initialize v6=-INF in ALL lanes before masking. Tail lanes cannot retain
    \ a prior iteration's value or incorrectly contribute zero to a negative max.
    6 $ff800000 v-literal,
    rdna-tensor/col-mask, rdna-tensor/fp32-load, wait-loads,
    rdna-tensor/restore,
    \ Full EXEC: v10=max(v10,v6) in every lane, then visit the next 32 columns.
    10 266 6 16 vop2,
    rdna-tensor/loop-end,
    \ Butterfly max requires ALL 32 lanes active. Result fills v10 in every lane.
    \ Save it in v11: sum-pass, will reuse v10, while v11 must survive to output.
    10 13 14 wave-max,
    11 266 v-mov, ;

\ Row sum pass: RMSNorm accumulates x*x; softmax accumulates exp(x-v11 max).
\ Live in for softmax: v11=row max. Live out: v8=normalization multiplier;
\ v11 is preserved. v10=sum, v6=contribution, v7/v9/v13/v14=scratch.
\ rdna-tensor helper: sum pass,.
: rdna-tensor/sum-pass,
    ( -- )
    10 128 v-mov,
    \ v10=0: lane-local running sum.
    rdna-tensor/loop-begin,
    \ Restart column traversal at v0 lane ID.
    \ Neutral v6=0 is written in ALL lanes. Loads and contribution arithmetic
    \ are masked, so an inactive softmax tail stays 0, not exp(0-rowmax).
    6 128 v-mov,
    rdna-tensor/col-mask, rdna-tensor/fp32-load, wait-loads,
    rdna-tensor/operation @ tensor-rmsnorm = if
    6 6 6 rdna-fmul,
    \ v6=x*x.
    else
    6 6 11 rdna-fsub,
    \ v6=x-rowmax.
    6 6 9 rdna-exp,
    \ v6=exp(v6); v9 is exp scratch.
    then
    rdna-tensor/restore,
    \ Full EXEC: add each contribution (zero for tails) and advance the loop.
    10 10 6 rdna-fadd,
    rdna-tensor/loop-end,
    10 13 14 wave-sum,
    \ v10=row sum in all lanes; scratch v13/14.
    rdna-tensor/operation @ tensor-rmsnorm = if
    \ Convert s12 column count to FP32 in v7, then v7=1/columns.
    7 12 v-mov,
    7 7 cvt-f32-u32,
    7 263 42 vop1,
    \ v8=mean(x*x); v7 is repurposed to epsilon bits from s22.
    8 10 7 rdna-fmul,
    7 22 v-mov,
    \ v8=rsqrt(mean(x*x)+epsilon), retained throughout row-output,.
    8 8 7 rdna-fadd,
    8 8 rsqrt-f32,
    else
    \ Softmax retains v11=max and v8=1/sum(exp(x-max)) for the output pass.
    8 266 42 vop1,
    then ;

\ Final row pass. Live in: v8=factor, plus v11=max for softmax; these survive
\ every loop iteration. v6 becomes output, v7 holds RMSNorm weight, v3/v4/v5
\ are input/weight/output offsets, and v9 is address/exp scratch.
\ rdna-tensor helper: row output,.
: rdna-tensor/row-output,
    ( -- )
    rdna-tensor/loop-begin,
    \ Reset v1 to lane ID and s24 to loop trips.
    rdna-tensor/col-mask,
    rdna-tensor/fp32-load,
    \ Start A[row,column] -> v6.
    rdna-tensor/out-offset,
    \ Compute v5 while the A load is pending.
    rdna-tensor/operation @ tensor-rmsnorm = if
    \ Weights are one shared FP32 vector, NOT one vector per matrix row.
    \ v4=column*4; v7=B[column] using s[6:7]. Wait for both A and B loads.
    4 130 1 24 vop2,
    7 4 6 0 global-load-b32,
    wait-loads,
    \ v6=x*v8*weight. v8 factor is never overwritten by this pass.
    6 6 8 rdna-fmul,
    6 6 7 rdna-fmul,
    else
    wait-loads,
    \ v6=exp(x-v11 max)*v8 reciprocal-sum; rdna-exp, clobbers only v9 scratch
    \ in addition to its v6 result. Both v8 and v11 stay live for the next tile.
    6 6 11 rdna-fsub,
    6 6 9 rdna-exp,
    6 6 8 rdna-fmul,
    then
    \ Only valid columns store v6 through s[8:9]+v5. Restore full EXEC before
    \ advancing to the next tile; the common epilogue later waits for stores.
    5 6 8 0 global-store-b32,
    rdna-tensor/restore, rdna-tensor/loop-end, ;

\ -------- M2 fused matrix-vector / batched-vector product --------
\ v12 is the batch/vector index (group X). Compute the current X byte offset
\ in v4, load FP32 X[batch,column] into v7, and wait for both W and X loads.
\ v9 is address scratch; v6 weight, v10 accumulator and v12 batch stay live.
\ rdna-tensor helper: vector load,.
: rdna-tensor/vector-load,
    ( -- )
    rdna-tensor/v-vector-offset rdna-tensor/v-column rdna-tensor/fp32-offset,
    \ v4=column*4.
    rdna-tensor/v-address-work rdna-tensor/v-vector-index rdna-tensor/vgpr-source rdna-tensor/s-vector-pitch v-mul-lo,
    rdna-tensor/v-vector-offset rdna-tensor/v-vector-offset rdna-tensor/vgpr-source rdna-tensor/v-address-work rdna-tensor/v-add-index,
    \ v4 += batch*vector pitch.
    rdna-tensor/v-vector-value rdna-tensor/v-vector-offset rdna-tensor/s-input-b 0 global-load-b32, ;

\ W is converted/dequantized into v6 ONLY for the element being multiplied.
\ There is no expanded FP32 matrix allocation. Q8_0 shares M1's 34-byte loader;
\ F16/BF16 share its exact expansion path. EXEC already masks column tails.
\ rdna-tensor helper: matrix value,.
: rdna-tensor/matrix-value,
    ( -- )
    rdna-tensor/q8-input? if rdna-tensor/q8-value, else rdna-tensor/input-offset, rdna-tensor/emit-value, then ;

\ The full row dot product is replicated in v10 after reduction. Compute
\ Y[batch,row]'s offset in v5, then let only lane zero store it: allowing all
\ lanes to store the same address would introduce a write/write race.
\ rdna-tensor helper: dot output,.
: rdna-tensor/dot-output,
    ( -- )
    rdna-tensor/v-output-offset rdna-tensor/v-vector-index rdna-tensor/vgpr-source rdna-tensor/s-output-pitch v-mul-lo,
    rdna-tensor/v-address-work rdna-tensor/v-row rdna-tensor/fp32-offset,
    \ v9=row*4.
    rdna-tensor/v-output-offset rdna-tensor/v-output-offset rdna-tensor/vgpr-source rdna-tensor/v-address-work rdna-tensor/v-add-index,
    1 rdna-tensor/inline-int rdna-tensor/v-lane 76 vopc,
    \ VCC = (inline 1 > lane ID).
    rdna-tensor/s-saved-exec wave-mask,
    \ Save full EXEC, select lane zero only.
    rdna-tensor/v-output-offset rdna-tensor/v-dot-sum rdna-tensor/s-output 0 global-store-b32,
    rdna-tensor/restore, ;

\ One complete wave computes one (batch,row) dot product. The column loop
\ visits lane, lane+32, ... with FP32 FMA accumulation in v10. An inactive
\ tail lane retains its prior partial sum; never clear the accumulator per tile.
\ v0/v2/v12 remain lane/row/batch IDs; v6/v7 are W/X, v3/v4/v9 are addresses,
\ v15 is Q8 scale, and v13/v14 are reduction scratch. No LDS or barriers.
\ rdna-tensor helper: gemv loop,.
: rdna-tensor/gemv-loop,
    {: | l-overlap :}
    ( overlap? -- )
    to l-overlap rdna-tensor/loop-begin, rdna-tensor/col-mask,
    l-overlap if rdna-tensor/vector-load, rdna-tensor/matrix-value, else rdna-tensor/matrix-value, rdna-tensor/vector-load, then
    wait-loads, rdna-tensor/v-dot-sum rdna-tensor/v-value rdna-tensor/v-vector-value rdna-tensor/v-dot-sum false v-fma,
    rdna-tensor/restore, rdna-tensor/loop-end, ;

\ rdna-tensor helper: gemv pass,.
: rdna-tensor/gemv-pass,
    {: | l-overlapped l-done :}
    ( -- )
    rdna-tensor/v-vector-index rdna-tensor/s-group-x v-mov,
    rdna-tensor/v-dot-sum 0 rdna-tensor/inline-int v-mov,
    gemv-load-policy@ gemv-load-auto = if
    flow-label flow-label to l-done to l-overlapped
    rdna-tensor/s-loop-trips gemv-overlap-min-trips 1+ rdna-tensor/inline-int s-cmp-lt, l-overlapped flow-scc0,
    false rdna-tensor/gemv-loop, l-done flow-jump,
    l-overlapped flow-mark true rdna-tensor/gemv-loop, l-done flow-mark
    else gemv-load-overlap? rdna-tensor/gemv-loop, then
    rdna-tensor/v-dot-sum rdna-tensor/v-exchange-index rdna-tensor/v-exchange-value wave-sum,
    rdna-tensor/dot-output, ;

\ tile rows.
\ -------- M2 tiled products: four row waves sharing two FP32 X vectors --------
\ One 128-thread workgroup covers Y[batch:batch+2,row:row+4], K tile=32.
\ Waves 0/1 produce X tiles; all four waves consume both. W is loaded once
\ per row/lane and reused for both output accumulators. Padded rows MUST stay
\ alive through every barrier; bounds are per-memory-operation EXEC masks.
4 constant rdna-tensor/tile-rows

\ tile vectors.
2 constant rdna-tensor/tile-vectors

\ tile threads.
128 constant rdna-tensor/tile-threads

\ tile vector bytes.
128 constant rdna-tensor/tile-vector-bytes

\ tile vgprs.
24 constant rdna-tensor/tile-vgprs

\ v wave index.
16 constant rdna-tensor/v-wave-index

\ v lds read address.
17 constant rdna-tensor/v-lds-read-address

\ v second vector.
18 constant rdna-tensor/v-second-vector

\ v second sum.
19 constant rdna-tensor/v-second-sum

\ v second batch.
20 constant rdna-tensor/v-second-batch

\ v lds write address.
21 constant rdna-tensor/v-lds-write-address

\ v producer batch.
22 constant rdna-tensor/v-producer-batch

\ Storage for tile lds base.
variable rdna-tensor/tile-lds-base

\ Discard process-local runtime state in saved images.
rdna-tensor/tile-lds-base cell volatile

\ Preserve the original local workitem index long enough to split wave/lane.
\ Group X selects a pair of vectors; group Y selects four weight rows.
\ rdna-tensor helper: tiled coordinates,.
: rdna-tensor/tiled-coordinates,
    ( -- )
    rdna-tensor/v-wave-index 5 rdna-tensor/inline-int rdna-tensor/v-lane 25 vop2,
    rdna-tensor/v-lane 31 rdna-tensor/inline-int rdna-tensor/v-lane 27 vop2,
    rdna-tensor/s-group-column rdna-tensor/s-group-x 1 rdna-tensor/inline-int s-shl,
    rdna-tensor/v-vector-index rdna-tensor/s-group-column v-mov,
    rdna-tensor/v-second-batch 1 rdna-tensor/inline-int rdna-tensor/v-vector-index rdna-tensor/v-add-index,
    rdna-tensor/v-producer-batch rdna-tensor/v-vector-index rdna-tensor/vgpr-source rdna-tensor/v-wave-index rdna-tensor/v-add-index,
    rdna-tensor/s-row-index rdna-tensor/s-group-y 2 rdna-tensor/inline-int s-shl,
    rdna-tensor/v-row rdna-tensor/s-row-index rdna-tensor/v-wave-index rdna-tensor/v-add-index,
    rdna-tensor/v-column rdna-tensor/v-lane rdna-tensor/vgpr-source v-mov,
    rdna-tensor/v-lds-read-address rdna-tensor/v-lane rdna-tensor/fp32-offset,
    rdna-tensor/v-lds-write-address 7 rdna-tensor/inline-int rdna-tensor/v-wave-index 24 vop2,
    rdna-tensor/v-lds-write-address rdna-tensor/v-lds-read-address rdna-tensor/vgpr-source rdna-tensor/v-lds-write-address rdna-tensor/v-add-index, ;

\ Producer waves are exactly 0 and 1. Their LDS addresses are disjoint:
\ wave*128 + lane*4. Only these waves may store into the 256-byte allocation.
\ rdna-tensor helper: producer mask,.
: rdna-tensor/producer-mask,
    ( -- )
    rdna-tensor/tile-vectors rdna-tensor/inline-int rdna-tensor/v-wave-index 76 vopc, rdna-tensor/s-saved-exec wave-mask, ;

\ Start every producer lane at +0, then load only if its K and batch are valid.
\ Nested masks use s26 (producer), s25 (K), s27 (batch); restore in reverse.
\ Keeping zeroes for tails initializes EVERY LDS slot on EVERY iteration.
\ rdna-tensor helper: tiled vectors,.
: rdna-tensor/tiled-vectors,
    ( -- )
    rdna-tensor/v-vector-value 0 rdna-tensor/inline-int v-mov,
    rdna-tensor/producer-mask,
    rdna-tensor/s-column-count rdna-tensor/v-column v-index-below, 25 wave-mask,
    rdna-tensor/s-vector-count rdna-tensor/v-producer-batch v-index-below, 27 wave-mask,
    rdna-tensor/v-vector-offset rdna-tensor/v-column rdna-tensor/fp32-offset,
    rdna-tensor/v-address-work rdna-tensor/v-producer-batch rdna-tensor/vgpr-source rdna-tensor/s-vector-pitch v-mul-lo,
    rdna-tensor/v-vector-offset rdna-tensor/v-vector-offset rdna-tensor/vgpr-source rdna-tensor/v-address-work rdna-tensor/v-add-index,
    rdna-tensor/v-vector-value rdna-tensor/v-vector-offset rdna-tensor/s-input-b 0 global-load-b32,
    wait-loads,
    27 wave-restore, 25 wave-restore, rdna-tensor/restore,
    rdna-tensor/producer-mask,
    rdna-tensor/v-lds-write-address rdna-tensor/v-vector-value rdna-tensor/tile-lds-base @ ds-store-b32,
    rdna-tensor/restore,
    lds-barrier,
    \ Producers finish writes; all waves meet.
    rdna-tensor/v-vector-value rdna-tensor/v-lds-read-address rdna-tensor/tile-lds-base @ ds-load-b32,
    rdna-tensor/v-second-vector rdna-tensor/v-lds-read-address rdna-tensor/tile-lds-base @ rdna-tensor/tile-vector-bytes + ds-load-b32,
    wait-scalar, ;

\ Both LDS results ready before FMAs.
\ Row validity is per wave, K validity per lane. Never exit a padded row wave:
\ it can still be an X producer needed by a valid neighboring row.
\ rdna-tensor helper: tiled weight,.
: rdna-tensor/tiled-weight,
    ( -- )
    rdna-tensor/v-value 0 rdna-tensor/inline-int v-mov,
    rdna-tensor/s-row-count rdna-tensor/v-row v-index-below, rdna-tensor/s-saved-exec wave-mask,
    rdna-tensor/s-column-count rdna-tensor/v-column v-index-below, 25 wave-mask,
    rdna-tensor/matrix-value,
    25 wave-restore, rdna-tensor/restore, ;

\ Only a valid row/batch's lane zero may write. The two accumulators are
\ reduced separately with full EXEC before either masked output operation.
\ rdna-tensor helper: tiled output,.
: rdna-tensor/tiled-output,
    {: | l-sum l-batch :}
    ( sum-vgpr batch-vgpr -- )
    to l-batch to l-sum
    rdna-tensor/s-row-count rdna-tensor/v-row v-index-below, rdna-tensor/s-saved-exec wave-mask,
    rdna-tensor/s-vector-count l-batch v-index-below, 25 wave-mask,
    1 rdna-tensor/inline-int rdna-tensor/v-lane 76 vopc, 27 wave-mask,
    rdna-tensor/v-output-offset l-batch rdna-tensor/vgpr-source rdna-tensor/s-output-pitch v-mul-lo,
    rdna-tensor/v-address-work rdna-tensor/v-row rdna-tensor/fp32-offset,
    rdna-tensor/v-output-offset rdna-tensor/v-output-offset rdna-tensor/vgpr-source rdna-tensor/v-address-work rdna-tensor/v-add-index,
    rdna-tensor/v-output-offset l-sum rdna-tensor/s-output 0 global-store-b32,
    27 wave-restore, 25 wave-restore, rdna-tensor/restore, ;

\ A single-buffered K tile needs TWO rendezvous points per iteration:
\ one after production and one after consumption, before a fast wave can
\ overwrite X while a slower wave is still reading the previous iteration.
\ rdna-tensor helper: tiled pass,.
: rdna-tensor/tiled-pass,
    ( -- )
    rdna-tensor/v-dot-sum 0 rdna-tensor/inline-int v-mov, rdna-tensor/v-second-sum 0 rdna-tensor/inline-int v-mov,
    rdna-tensor/loop-begin,
    rdna-tensor/tiled-vectors, rdna-tensor/tiled-weight,
    rdna-tensor/v-dot-sum rdna-tensor/v-value rdna-tensor/v-vector-value rdna-tensor/v-dot-sum false v-fma,
    rdna-tensor/v-second-sum rdna-tensor/v-value rdna-tensor/v-second-vector rdna-tensor/v-second-sum false v-fma,
    lds-barrier,
    \ All reads consumed before tile reuse.
    rdna-tensor/loop-end,
    rdna-tensor/v-dot-sum rdna-tensor/v-exchange-index rdna-tensor/v-exchange-value wave-sum,
    rdna-tensor/v-second-sum rdna-tensor/v-exchange-index rdna-tensor/v-exchange-value wave-sum,
    rdna-tensor/v-dot-sum rdna-tensor/v-vector-index rdna-tensor/tiled-output,
    rdna-tensor/v-second-sum rdna-tensor/v-second-batch rdna-tensor/tiled-output, ;

\ Preserve incoming group IDs before pointer loads reuse SGPRs. X groups
\ cover consecutive wave-lanes columns; Y directly selects a matrix row.
\ rdna-tensor helper: entry coordinates,.
: rdna-tensor/entry-coordinates,
    ( -- )
    rdna-tensor/tiled? if rdna-tensor/tiled-coordinates, exit then
    rdna-tensor/s-group-column rdna-tensor/s-group-x rdna-tensor/wave-lane-shift rdna-tensor/inline-int s-shl,
    rdna-tensor/s-row-index rdna-tensor/s-group-y s-mov,
    rdna-tensor/v-column rdna-tensor/s-group-column rdna-tensor/v-lane rdna-tensor/v-add-index,
    rdna-tensor/v-row rdna-tensor/s-row-index v-mov, ;

\ Load a field relative to the descriptor-provided s[0:1] kernarg pointer.
\ rdna-tensor helper: pointer argument,.
: rdna-tensor/pointer-argument,
    {: | l-target l-offset :}
    ( dst-sgpr-pair byte-offset -- )
    to l-offset to l-target l-target rdna-tensor/s-arg-base l-offset s-load-b64, ;

\ Scalar fields are u32 (epsilon is carried as FP32 bits in an SGPR).
\ rdna-tensor helper: scalar argument,.
: rdna-tensor/scalar-argument,
    {: | l-target l-offset :}
    ( dst-sgpr byte-offset -- )
    to l-offset to l-target l-target rdna-tensor/s-arg-base l-offset s-load-b32, ;

\ Set up the fixed register ledger for the body. Wait for every SMEM load
\ before a branch or vector instruction consumes its pointer/shape/epsilon.
\ rdna-tensor helper: tensor arguments,.
: rdna-tensor/tensor-arguments,
    ( -- )
    rdna-tensor/s-input-a rdna-tensor/arg-input-a rdna-tensor/pointer-argument,
    rdna-tensor/s-input-b rdna-tensor/arg-input-b rdna-tensor/pointer-argument,
    rdna-tensor/s-output rdna-tensor/arg-output rdna-tensor/pointer-argument,
    rdna-tensor/s-column-count rdna-tensor/arg-columns rdna-tensor/scalar-argument,
    rdna-tensor/s-row-count rdna-tensor/arg-rows rdna-tensor/scalar-argument,
    rdna-tensor/s-source-row-count rdna-tensor/arg-source-rows rdna-tensor/scalar-argument,
    rdna-tensor/s-loop-trips rdna-tensor/arg-loop-trips rdna-tensor/scalar-argument,
    rdna-tensor/s-input-pitch rdna-tensor/arg-input-pitch rdna-tensor/scalar-argument,
    rdna-tensor/s-output-pitch rdna-tensor/arg-output-pitch rdna-tensor/scalar-argument,
    rdna-tensor/s-epsilon rdna-tensor/arg-epsilon rdna-tensor/scalar-argument,
    rdna-tensor/gemv? if
    rdna-tensor/s-vector-count rdna-tensor/arg-vector-count rdna-tensor/scalar-argument,
    rdna-tensor/s-vector-pitch rdna-tensor/arg-vector-pitch rdna-tensor/scalar-argument,
    then
    rdna-tensor/binary? if rdna-tensor/s-vector-pitch rdna-tensor/arg-vector-pitch rdna-tensor/scalar-argument, then
    wait-scalar, ;

\ These are UNIFORM exits: the whole wave skips padded rows or empty work.
\ No individual lane exits ahead of a reduction; column tails use EXEC masks.
\ rdna-tensor helper: empty work guards,.
: rdna-tensor/empty-work-guards,
    {: | l-done :}
    ( done-label -- )
    to l-done
    rdna-tensor/tiled? if exit then
    \ Padded row waves must survive every barrier.
    rdna-tensor/gemv? if
    rdna-tensor/s-group-x rdna-tensor/s-vector-count s-cmp-lt, l-done flow-scc0,
    then
    rdna-tensor/s-row-index rdna-tensor/s-row-count s-cmp-lt, l-done flow-scc0,
    rdna-tensor/s-column-count 0 rdna-tensor/inline-int s-cmp-eq, l-done flow-scc1,
    rdna-tensor/s-loop-trips 0 rdna-tensor/inline-int s-cmp-eq, l-done flow-scc1, ;

\ M2 emits a fused dot loop and one leader store per (batch,row).
\ Stable softmax first reduces a row maximum. Both row kernels then reduce
\ their sum and make a separate masked output pass. Others emit a pointwise pass.
\ rdna-tensor helper: tensor body,.
: rdna-tensor/tensor-body,
    ( -- )
    rdna-tensor/tiled? if rdna-tensor/tiled-pass, exit then
    rdna-tensor/gemv? if rdna-tensor/gemv-pass, else rdna-tensor/row-reduction? if
    rdna-tensor/operation @ tensor-softmax = if rdna-tensor/max-pass, then rdna-tensor/sum-pass, rdna-tensor/row-output,
    else rdna-tensor/elementwise, then then ;

\ Join all uniform exits, complete stores, resolve branches, then describe
\ the same wave32/Y-ID/register contract to ELF. No scratch or LDS is required.
\ rdna-tensor helper: tensor object.
: rdna-tensor/tensor-object
    ( done-label -- elf-address elf-size )
    flow-mark wait-stores, endpgm, flow-resolve
    elf-defaults true elf-workgroup-y !
    rdna-tensor/tiled? if rdna-tensor/tile-vgprs elf-vgprs ! lds-bytes elf-lds-bytes !
    else rdna-tensor/tensor-vgpr-count elf-vgprs ! then
    code@ tensor-abi-bytes make-code-object ;

\ -------- Host validation and physical dispatch --------
\ A zero logical dimension is a host no-op; never submit an empty AQL grid.
\ rdna-tensor helper: empty tensor?.
: rdna-tensor/empty-tensor?
    ( -- flag )
    rdna-tensor/column-count 0= rdna-tensor/row-count 0= or rdna-tensor/gemv? if rdna-tensor/vector-count 0= or then ;

\ Q8_0's input row must contain whole blocks before computing its byte span.
\ rdna-tensor helper: check q8 rows.
: rdna-tensor/check-q8-rows
    ( -- )
    rdna-tensor/q8-input? if
    rdna-tensor/column-count rdna-tensor/q8-block-elements mod
    s" Q8_0 rows need complete 32-value blocks" ?err
    then ;

\ Validate the accessed A/output spans, alignment and read/write permissions.
\ Gather sizes A using source rows. M2 output is N rows of M FP32 values;
\ M1 output is rows of columns FP32 values.
\ rdna-tensor helper: check main buffers.
: rdna-tensor/check-main-buffers
    ( -- )
    rdna-tensor/input-a @ rdna-tensor/row-bytes rdna-tensor/source-row-count rdna-tensor/input-pitch rdna-tensor/span rdna-tensor/input-alignment false rdna-tensor/check-buffer
    rdna-tensor/gemv? if rdna-tensor/row-count rdna-tensor/f32-bytes * rdna-tensor/vector-count else rdna-tensor/column-count rdna-tensor/f32-bytes * rdna-tensor/row-count then
    rdna-tensor/output-pitch rdna-tensor/span rdna-tensor/output @ swap rdna-tensor/f32-bytes true rdna-tensor/check-buffer ;

\ Row pitches must preserve the scalar/block alignment at every row boundary.
\ rdna-tensor helper: check pitches.
: rdna-tensor/check-pitches
    ( -- )
    rdna-tensor/input-pitch rdna-tensor/input-alignment mod rdna-tensor/output-pitch rdna-tensor/f32-bytes 1- and or
    s" tensor pitch alignment mismatch" ?err ;

\ Only size-preserving pointwise operations can overwrite their exact input,
\ and the pitches must also agree. All partial overlaps remain forbidden.
\ rdna-tensor helper: exact in place?.
: rdna-tensor/exact-in-place?
    ( -- flag )
    rdna-tensor/operation @ tensor-copy = rdna-tensor/operation @ tensor-relu = or rdna-tensor/operation @ tensor-silu = or
    rdna-tensor/binary? or
    rdna-tensor/input-pitch rdna-tensor/output-pitch = and ;

\ This rule applies to A for every kernel. B is checked by its specific rule.
\ rdna-tensor helper: check input alias.
: rdna-tensor/check-input-alias
    ( -- ) rdna-tensor/input-a @ rdna-tensor/output @ rdna-tensor/exact-in-place? rdna-tensor/no-alias ;

\ Validate positive finite normal epsilon by IEEE bits, without host FP state.
\ rdna-tensor helper: check epsilon.
: rdna-tensor/check-epsilon
    ( -- )
    rdna-tensor/arg-epsilon rdna-tensor/field
    dup rdna-tensor/f32-sign-mask and over rdna-tensor/f32-magnitude-mask and rdna-tensor/f32-smallest-normal < or
    swap rdna-tensor/f32-exponent-mask and rdna-tensor/f32-exponent-mask = or
    s" RMSNorm epsilon must be positive finite normal FP32" ?err ;

\ B is one shared FP32 weight vector. It must remain disjoint from output.
\ rdna-tensor helper: check rmsnorm.
: rdna-tensor/check-rmsnorm
    ( -- )
    rdna-tensor/input-b @ rdna-tensor/column-count rdna-tensor/f32-bytes * rdna-tensor/f32-bytes false rdna-tensor/check-buffer
    rdna-tensor/input-b @ rdna-tensor/output @ false rdna-tensor/no-alias rdna-tensor/check-epsilon ;

\ B is a contiguous U32 index vector. Read it only between completed launches,
\ and reject every out-of-range row before dispatch. GPU code masks it again.
\ rdna-tensor helper: check gather.
: rdna-tensor/check-gather
    ( -- )
    rdna-tensor/gather-row-count 0= s" gather source has no rows" ?err
    rdna-tensor/input-b @ rdna-tensor/row-count rdna-tensor/u32-bytes * rdna-tensor/u32-bytes false rdna-tensor/check-buffer
    rdna-tensor/input-b @ rdna-tensor/output @ false rdna-tensor/no-alias
    rdna-tensor/input-b @ gpu-host drop rdna-tensor/row-count 0 do
    dup i rdna-tensor/u32-bytes * + u32-field@ rdna-tensor/gather-row-count >= s" gather index outside source" ?err
    loop drop ;

\ Bound physical X=vector-count*wave-lanes before narrowing it to AQL u32.
\ Check this ahead of potentially huge buffer spans for a useful grid error.
\ rdna-tensor helper: check vector grid.
: rdna-tensor/check-vector-grid
    ( -- )
    rdna-tensor/gemv? if
    rdna-tensor/tiled? if rdna-tensor/vector-count rdna-tensor/tile-vectors 1- + rdna-tensor/tile-vectors / rdna-tensor/tile-threads *
    else rdna-tensor/vector-count rdna-tensor/wave-lanes * then
    rdna-tensor/max-u32-offset > s" matrix vector batch exceeds AQL grid" ?err
    then ;

\ B holds vector-count contiguous FP32 vectors, separated by vector-pitch.
\ Output is disjoint from both operands. W may be F32/F16/BF16/Q8_0.
\ rdna-tensor helper: check gemv.
: rdna-tensor/check-gemv
    ( -- )
    rdna-tensor/input-b @ rdna-tensor/column-count rdna-tensor/f32-bytes * rdna-tensor/vector-count rdna-tensor/vector-pitch rdna-tensor/span rdna-tensor/f32-bytes false rdna-tensor/check-buffer
    rdna-tensor/vector-pitch rdna-tensor/f32-bytes mod s" matrix vector pitch alignment mismatch" ?err
    rdna-tensor/input-b @ rdna-tensor/output @ false rdna-tensor/no-alias ;

\ Pointwise B must cover the same logical matrix. Exact B/output alias is
\ safe only with identical pitches; all inputs are loaded before the store.
\ rdna-tensor helper: check binary.
: rdna-tensor/check-binary
    ( -- )
    rdna-tensor/input-b @ rdna-tensor/column-count rdna-tensor/f32-bytes * rdna-tensor/row-count rdna-tensor/vector-pitch rdna-tensor/span rdna-tensor/f32-bytes false rdna-tensor/check-buffer
    rdna-tensor/vector-pitch rdna-tensor/f32-bytes mod s" binary B pitch alignment mismatch" ?err
    rdna-tensor/input-b @ rdna-tensor/output @ rdna-tensor/vector-pitch rdna-tensor/output-pitch = rdna-tensor/no-alias ;

\ Common checks precede operation-specific B/epsilon/index validation. Nothing
\ below changes the queue or submits GPU work if validation throws.
\ rdna-tensor helper: check tensor.
: rdna-tensor/check-tensor
    ( -- )
    rdna-tensor/check-vector-grid rdna-tensor/check-q8-rows rdna-tensor/check-main-buffers rdna-tensor/check-pitches rdna-tensor/check-input-alias
    rdna-tensor/gemv? if rdna-tensor/check-gemv then rdna-tensor/binary? if rdna-tensor/check-binary then
    rdna-tensor/operation @ case
    tensor-rmsnorm of rdna-tensor/check-rmsnorm endof
    tensor-gather of rdna-tensor/check-gather endof
    endcase ;

\ Ceiling(columns/wave-lanes) is the uniform loop count for row reductions.
\ Pointwise kernels instead dispatch that many waves once; row reductions
\ dispatch exactly one whole wave per row and traverse columns in their loop.
\ M2 uses N whole X waves per Y row, one wave per (batch,row) dot product.
\ rdna-tensor helper: tensor grid.
: rdna-tensor/tensor-grid
    ( -- physical-columns physical-rows )
    rdna-tensor/column-count rdna-tensor/wave-lanes 1- + rdna-tensor/wave-lanes / dup rdna-tensor/args rdna-tensor/arg-loop-trips + l!
    rdna-tensor/tiled? if drop
    rdna-tensor/vector-count rdna-tensor/tile-vectors 1- + rdna-tensor/tile-vectors / rdna-tensor/tile-threads *
    rdna-tensor/row-count rdna-tensor/tile-rows 1- + rdna-tensor/tile-rows / exit then
    rdna-tensor/gemv? if drop rdna-tensor/vector-count rdna-tensor/wave-lanes * else
    rdna-tensor/row-reduction? if drop rdna-tensor/wave-lanes else rdna-tensor/wave-lanes * then
    then rdna-tensor/row-count ;

\ B is required for gather(indices), RMSNorm(weights), M2(FP32 vectors)
\ and M3 binary matrices;
\ otherwise B may be zero. All handles
\ remain retained through gpu-bind; unbind pointer slots before explicit free.
\ rdna-tensor helper: tensor buffers.
: tensor-buffers
    ( a b out -- )
    rdna-tensor/output ! rdna-tensor/input-b ! rdna-tensor/input-a ! rdna-tensor/args drop
    rdna-tensor/input-a @ rdna-tensor/arg-input-a gpu-bind rdna-tensor/output @ rdna-tensor/arg-output gpu-bind
    rdna-tensor/input-b @ ?dup if rdna-tensor/arg-input-b gpu-bind else rdna-tensor/arg-input-b gpu-unbind then ;

\ Contiguous rows with optional positive byte pitches; no arbitrary inner
\ stride in M1. Gather's A pitch describes source rows, output rows index B.
\ rdna-tensor helper: tensor layout.
: tensor-layout
    {: | l-cols l-rows l-ap l-op :}
    ( cols rows input-pitch output-pitch -- )
    to l-op to l-ap to l-rows to l-cols rdna-tensor/args drop
    l-cols rdna-tensor/u32? rdna-tensor/args rdna-tensor/arg-columns + l! l-rows rdna-tensor/u32? rdna-tensor/args rdna-tensor/arg-rows + l!
    l-ap rdna-tensor/u32? rdna-tensor/args rdna-tensor/arg-input-pitch + l! l-op rdna-tensor/u32? rdna-tensor/args rdna-tensor/arg-output-pitch + l! ;

\ Matrix layout: reduction width K, output channels M, vector batch N.
\ W is M rows of K values; X is N FP32 rows of K; Y is N FP32 rows of M.
\ Pitches are bytes between rows, so vectors and output may include gaps.
\ Set this before tensor-code for one of tensor-gemv-*; N=1 is ordinary GEMV.
\ rdna-tensor helper: tensor gemv layout.
: tensor-gemv-layout
    {: | l-k l-m l-n l-wp l-xp l-yp :}
    ( K M N weight-pitch vector-pitch output-pitch -- )
    to l-yp to l-xp to l-wp to l-n to l-m to l-k
    l-k l-m l-wp l-yp tensor-layout
    l-n rdna-tensor/u32? rdna-tensor/args rdna-tensor/arg-vector-count + l!
    l-xp rdna-tensor/u32? rdna-tensor/args rdna-tensor/arg-vector-pitch + l! ;

\ M3 binary matrices use B's independent byte pitch (same field as M2 X).
\ rdna-tensor helper: tensor b pitch!.
: tensor-b-pitch!
    ( bytes -- ) rdna-tensor/u32? rdna-tensor/args rdna-tensor/arg-vector-pitch + l! ;

\ Gather needs the number of rows in A, independently of its output row count.
\ rdna-tensor helper: tensor source rows!.
: tensor-source-rows!
    ( rows -- ) rdna-tensor/u32? rdna-tensor/args rdna-tensor/arg-source-rows + l! ;

\ Store FP32 epsilon; check-rmsnorm validates its bits before submission.
\ rdna-tensor helper: tensor epsilon!.
: tensor-epsilon!
    ( -- ) ( F: epsilon -- ) rdna-tensor/args rdna-tensor/arg-epsilon + sf! ;

\ Build a complete kernel in host Forth: preserve entry IDs, load the named
\ ABI fields, add uniform empty-work exits, emit the selected arithmetic body,
\ and package its resolved instructions as ELF. Also select its host validation
\ policy; tensor-run must follow a MATCHING gpu-kernel load.
\ Select validation for an already cached matching code object. The caller
\ must load that object's ELF with gpu-kernel before tensor-run.
\ rdna-tensor helper: tensor select.
: tensor-select
    ( operation -- )
    dup tensor-copy rdna-tensor/#tensor-operations within 0= s" unknown tensor operation" ?err rdna-tensor/operation ! ;

\ rdna-tensor helper: tensor code base.
: tensor-code-base
    {: | l-done :}
    ( operation -- elf-address elf-size )
    tensor-select
    reset-code flow-reset lds-reset
    rdna-tensor/tiled? if rdna-tensor/tile-vectors rdna-tensor/tile-vector-bytes * rdna-tensor/tile-vector-bytes lds-allocate rdna-tensor/tile-lds-base ! then
    flow-label to l-done
    rdna-tensor/entry-coordinates, rdna-tensor/tensor-arguments, l-done rdna-tensor/empty-work-guards,
    rdna-tensor/tensor-body, l-done rdna-tensor/tensor-object ;

\ rdna-tensor helper: tensor policy code base.
: tensor-policy-code-base
    ( operation overlap? -- elf bytes )
    gemv-load-policy@ >r gemv-load-policy! tensor-code-base r> gemv-load-policy! ;

\ rdna-tensor helper: tensor code.
: tensor-code
    ( operation -- elf bytes )
    dup tensor-select gemv-load-policy@ 0 2 ['] tensor-policy-code-base prepared-code ;

\ Known product dimensions choose a prepared reference/overlap object on the host.
\ rdna-tensor helper: tensor shaped code.
: tensor-shaped-code
    {: | l-op l-columns l-rows l-policy :}
    ( operation K M -- elf bytes )
    to l-rows to l-columns to l-op 0 to l-policy gemv-load-policy@ to l-policy
    l-columns l-rows gemv-policy-for-shape gemv-load-policy!
    l-op tensor-code l-policy gemv-load-policy! ;

\ Run only after every required span, access, alias and operation-specific
\ argument has passed validation. Keep logical emptiness separate from the
\ physical whole-wave grid; gpu-dispatch performs the synchronous submission.
\ rdna-tensor helper: tensor run.
: tensor-run
    ( -- )
    rdna-tensor/args drop rdna-tensor/empty-tensor? if exit then
    rdna-tensor/check-tensor rdna-tensor/tensor-grid
    rdna-tensor/tiled? if rdna-tensor/tile-threads gpu-dispatch-group else gpu-dispatch then ;

