\ Firth port of rdna35/rdna_quant.f.
\ Native Q0 quantized conversion and fused W[M,K]*X[N,K] products.
\ Requires asm/scalar/flow/math/memory/reduce/ELF/HSA and quant_host.
\ ABI: A=0,X=8,Y=16; K=48,M=52,trips=60,Ap=64,Yp=72,N=96,Xp=100.
\ Each wave produces one row/vector dot, or 32 decoded row elements.
\ Storage for kind.
variable rdna-quant/kind

\ Discard process-local runtime state in saved images.
rdna-quant/kind cell volatile

\ Storage for product.
variable rdna-quant/product

\ Discard process-local runtime state in saved images.
rdna-quant/product cell volatile

\ Storage for a buffer.
variable rdna-quant/a-buffer

\ Discard process-local runtime state in saved images.
rdna-quant/a-buffer cell volatile

\ Storage for x buffer.
variable rdna-quant/x-buffer

\ Discard process-local runtime state in saved images.
rdna-quant/x-buffer cell volatile

\ Storage for y buffer.
variable rdna-quant/y-buffer

\ Discard process-local runtime state in saved images.
rdna-quant/y-buffer cell volatile

\ Compile-time weight pointer SGPR pair; ordinary bodies remain byte-identical.
\ Storage for weight base.
variable rdna-quant/weight-base

4 rdna-quant/weight-base !
\ Independent code-generation options: paired metadata, packed Q5 high bits,
\ packed IQ4 byte lookup. Preserved in every prepared key, no hot-path branch.
\ Storage for decode policy.
variable rdna-quant/decode-policy

6 rdna-quant/decode-policy !

\ rdna-quant helper: quant packed policy!.
: quant-packed-policy!
    ( mask -- )
    dup 0 8 within 0= s" unsupported packed decode policy" ?err rdna-quant/decode-policy ! ;

\ rdna-quant helper: quant packed policy@.
: quant-packed-policy@
    ( -- mask ) rdna-quant/decode-policy @ ;

\ rdna-quant helper: args.
: rdna-quant/args
    gpu-argument-bytes 128 <> s" quantized kernels require 128-byte arguments" ?err gpu-arguments ;

\ rdna-quant helper: u32?.
: rdna-quant/u32?
    dup 0< over $ffffffff > or s" quantized field exceeds u32" ?err ;

\ rdna-quant helper: f@arg.
: rdna-quant/f@arg
    rdna-quant/args + u32-field@ ;

\ rdna-quant helper: vv.
: rdna-quant/vv
    256 + ;

\ rdna-quant helper: imm.
: rdna-quant/imm
    128 + ;

\ Prefer the ISA inline integer encodings so LLVM emits the same bytes.
\ rdna-quant helper: integer,.
: rdna-quant/integer,
    {: | l-target l-value :}
    ( target value -- )
    to l-value to l-target l-value 0 65 within if l-target l-value rdna-quant/imm v-mov, else
    l-value -16 0 within if l-target l-value negate 192 + v-mov, else
    l-target l-value $ffffffff and v-literal, then then ;

\ rdna-quant helper: add,.
: rdna-quant/add,
    37 vop2, ;

\ rdna-quant helper: and,.
: rdna-quant/and,
    27 vop2, ;

\ rdna-quant helper: shr,.
: rdna-quant/shr,
    25 vop2, ;

\ rdna-quant helper: shl,.
: rdna-quant/shl,
    24 vop2, ;

\ rdna-quant helper: mask,.
: rdna-quant/mask,
    12 1 v-index-below, 26 wave-mask, ;

\ rdna-quant helper: restore,.
: rdna-quant/restore,
    26 wave-restore, ;

\ Live registers: v0 lane, v1 column, v2 row, v5 output address, v7 X,
\ v10 accumulator, v12 vector. Decoder scratch: v3/4/8/9/11/15..24.
\ v3 = row*Ap + block*blockbytes; v15=within-block column, v16=32-value group.
\ rdna-quant helper: block address,.
: rdna-quant/block-address,
    {: | l-elements l-bytes :}
    rdna-quant/kind @ quant-block to l-bytes to l-elements
    l-elements 256 = if 4 255 v-literal, 15 4 rdna-quant/vv 1 rdna-quant/and, else 15 31 rdna-quant/imm 1 rdna-quant/and, then
    3 l-elements 32 = if 5 else 8 then rdna-quant/imm 1 rdna-quant/shr,
    4 l-bytes rdna-quant/integer, 3 3 rdna-quant/vv 4 rdna-quant/vv v-mul-lo,
    4 2 rdna-quant/vv 16 v-mul-lo, 3 3 rdna-quant/vv 4 rdna-quant/add,
    rdna-quant/kind @ quant-iq4-nl <> rdna-quant/decode-policy @ 1 and 0<> and if
    \ Exactly the same four bytes as the two half loads, including 2-byte
    \ aligned rows. GLOBAL supports the unaligned dword; no block overread.
    8 3 rdna-quant/weight-base @ 0 global-load-b32, wait-loads,
    9 16 rdna-quant/imm 8 rdna-quant/shr,
    else
    8 3 rdna-quant/weight-base @ 0 global-load-u16,
    rdna-quant/kind @ quant-iq4-nl <> if 9 3 rdna-quant/weight-base @ 2 global-load-u16, then wait-loads,
    then
    8 8 cvt-f32-f16,
    rdna-quant/kind @ quant-iq4-nl <> if 9 9 cvt-f32-f16, then ;

\ Q5_1/IQ4_NL put lanes 0..15 in low nibbles, 16..31 in high nibbles.
\ rdna-quant helper: small nibble,.
: rdna-quant/small-nibble,
    4 15 rdna-quant/imm 15 rdna-quant/and, 4 4 rdna-quant/vv 3 rdna-quant/add,
    17 4 rdna-quant/weight-base @ rdna-quant/kind @ quant-iq4-nl = if 2 else 8 then global-load-u8,
    22 16 rdna-quant/imm 15 rdna-quant/and, 22 2 rdna-quant/imm 22 rdna-quant/shr,
    wait-loads, 11 22 rdna-quant/vv 17 rdna-quant/shr, 11 15 rdna-quant/imm 11 rdna-quant/and, ;

\ rdna-quant helper: q5 one,.
: rdna-quant/q5-one,
    rdna-quant/decode-policy @ 2 and if
    \ Start all 32 high bits before the nibble load; its wait completes both.
    21 3 rdna-quant/weight-base @ 4 global-load-b32, rdna-quant/small-nibble,
    else
    rdna-quant/small-nibble, 21 3 rdna-quant/weight-base @ 4 global-load-u16, 22 3 rdna-quant/weight-base @ 6 global-load-u16, wait-loads,
    22 16 rdna-quant/imm 22 rdna-quant/shl, 21 21 rdna-quant/vv 22 28 vop2,
    then
    21 15 rdna-quant/vv 21 rdna-quant/shr, 21 1 rdna-quant/imm 21 rdna-quant/and, 21 4 rdna-quant/imm 21 rdna-quant/shl,
    11 11 rdna-quant/vv 21 28 vop2,
    6 11 cvt-f32-u32, 6 6 8 rdna-fmul, 6 6 9 rdna-fadd, ;

\ A small constant lookup avoids an extra GPU buffer/ABI dependency. Compare
\ ascending thresholds and select the last value whose index is <= the code.
\ rdna-quant helper: iq4 linear reference,.
: rdna-quant/iq4-linear-reference,
    rdna-quant/small-nibble, 6 0 quant-iq-value rdna-quant/integer,
    16 1 do 21 i 1- rdna-quant/imm v-mov, 20 i quant-iq-value rdna-quant/integer,
    11 rdna-quant/vv 21 76 vopc, 6 6 rdna-quant/vv 20 1 vop2,
    loop 6 6 cvt-f32-i32, 6 6 8 rdna-fmul, ;

\ The on-disk IQ4_NL table packed as signed bytes, four per dword.
\ Storage for iq packed.
create rdna-quant/iq-packed

$bfad9881 , $f6eaddcf , $26190d01 , $71594535 ,

\ rdna-quant helper: iq4 packed,.
: rdna-quant/iq4-packed,
    rdna-quant/small-nibble, 6 rdna-quant/iq-packed @ rdna-quant/integer,
    4 1 do 21 i 4 * 1- rdna-quant/integer, 20 rdna-quant/iq-packed i cells + @ rdna-quant/integer,
    11 rdna-quant/vv 21 76 vopc, 6 6 rdna-quant/vv 20 1 vop2,
    loop
    21 3 rdna-quant/imm 11 rdna-quant/and, 21 3 rdna-quant/imm 21 rdna-quant/shl, 6 21 rdna-quant/vv 6 rdna-quant/shr,
    6 24 rdna-quant/imm 6 rdna-quant/shl, 6 24 rdna-quant/imm 6 26 vop2,
    6 6 cvt-f32-i32, 6 6 8 rdna-fmul, ;

\ rdna-quant helper: iq4 nonlinear,.
: rdna-quant/iq4-nonlinear,
    rdna-quant/decode-policy @ 4 and if rdna-quant/iq4-packed, else rdna-quant/iq4-linear-reference, then ;

\ K blocks group 256 values as four 64-value pairs. Each pair shares 32
\ nibble bytes; Q5_K adds one high-bit byte per lane, with one bit per group.
\ rdna-quant helper: k nibble,.
: rdna-quant/k-nibble,
    16 5 rdna-quant/imm 15 rdna-quant/shr,
    4 6 rdna-quant/imm 15 rdna-quant/shr, 4 5 rdna-quant/imm 4 rdna-quant/shl,
    23 31 rdna-quant/imm 15 rdna-quant/and, 4 4 rdna-quant/vv 23 rdna-quant/add, 4 4 rdna-quant/vv 3 rdna-quant/add,
    17 4 rdna-quant/weight-base @ rdna-quant/kind @ quant-q5-k = if 48 else 16 then global-load-u8,
    22 1 rdna-quant/imm 16 rdna-quant/and, 22 2 rdna-quant/imm 22 rdna-quant/shl, wait-loads,
    11 22 rdna-quant/vv 17 rdna-quant/shr, 11 15 rdna-quant/imm 11 rdna-quant/and,
    rdna-quant/kind @ quant-q5-k = if
    4 31 rdna-quant/imm 15 rdna-quant/and, 4 4 rdna-quant/vv 3 rdna-quant/add,
    21 4 rdna-quant/weight-base @ 16 global-load-u8, wait-loads,
    21 16 rdna-quant/vv 21 rdna-quant/shr, 21 1 rdna-quant/imm 21 rdna-quant/and, 21 4 rdna-quant/imm 21 rdna-quant/shl,
    11 11 rdna-quant/vv 21 28 vop2,
    then ;

\ Decode the interleaved six-bit group scales/minima. All byte addresses stay
\ inside the block even for g<4; CNDMASK then selects the applicable formula.
\ rdna-quant helper: k scales,.
: rdna-quant/k-scales,
    4 16 rdna-quant/vv 3 rdna-quant/add,
    18 4 rdna-quant/weight-base @ 4 global-load-u8, 19 4 rdna-quant/weight-base @ 8 global-load-u8, 20 4 rdna-quant/weight-base @ 0 global-load-u8, wait-loads,
    21 63 rdna-quant/imm 18 rdna-quant/and, 22 63 rdna-quant/imm 19 rdna-quant/and,
    23 6 rdna-quant/imm 18 rdna-quant/shr, 23 4 rdna-quant/imm 23 rdna-quant/shl,
    24 4 rdna-quant/imm 19 rdna-quant/shr, 23 23 rdna-quant/vv 24 28 vop2,
    24 6 rdna-quant/imm 20 rdna-quant/shr, 24 4 rdna-quant/imm 24 rdna-quant/shl,
    20 15 rdna-quant/imm 19 rdna-quant/and, 24 24 rdna-quant/vv 20 28 vop2,
    4 rdna-quant/imm 16 76 vopc,
    18 24 rdna-quant/vv 21 1 vop2, 19 23 rdna-quant/vv 22 1 vop2,
    18 18 cvt-f32-u32, 19 19 cvt-f32-u32,
    8 8 18 rdna-fmul, 9 9 19 rdna-fmul, ;

\ rdna-quant helper: value,.
: rdna-quant/value,
    rdna-quant/block-address,
    rdna-quant/kind @ case quant-q5-1 of rdna-quant/q5-one, endof quant-iq4-nl of rdna-quant/iq4-nonlinear, endof
    rdna-quant/k-nibble, rdna-quant/k-scales, 6 11 cvt-f32-u32, 6 6 8 rdna-fmul, 6 6 9 rdna-fsub,
    endcase ;

\ rdna-quant helper: arguments,.
: rdna-quant/arguments,
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64,
    12 0 48 s-load-b32, 13 0 52 s-load-b32, 15 0 60 s-load-b32,
    16 0 64 s-load-b32, 18 0 72 s-load-b32, 19 0 96 s-load-b32, 20 0 100 s-load-b32,
    wait-scalar, 2 3 v-mov, 12 2 v-mov, ;

\ rdna-quant helper: decode,.
: rdna-quant/decode,
    4 2 v-mov, 4 5 rdna-quant/imm 4 rdna-quant/shl, 1 0 rdna-quant/vv 4 rdna-quant/add,
    rdna-quant/mask, 5 2 rdna-quant/vv 18 v-mul-lo, 4 2 rdna-quant/imm 1 rdna-quant/shl, 5 5 rdna-quant/vv 4 rdna-quant/add,
    rdna-quant/value, 5 6 8 0 global-store-b32, rdna-quant/restore, ;

\ rdna-quant helper: vector load,.
: rdna-quant/vector-load,
    4 2 rdna-quant/imm 1 rdna-quant/shl, 23 12 rdna-quant/vv 20 v-mul-lo, 4 4 rdna-quant/vv 23 rdna-quant/add,
    7 4 6 0 global-load-b32, ;

\ rdna-quant helper: dot loop,.
: rdna-quant/dot-loop,
    {: | l-decoder l-overlap l-again :}
    ( decoder overlap? -- )
    to l-overlap to l-decoder 0 to l-again
    1 0 rdna-quant/vv v-mov, 24 15 s-mov,
    flow-label to l-again l-again flow-mark rdna-quant/mask,
    l-overlap if rdna-quant/vector-load, l-decoder execute else l-decoder execute rdna-quant/vector-load, then wait-loads,
    10 6 7 10 false v-fma, rdna-quant/restore,
    1 32 rdna-quant/imm 1 rdna-quant/add, 24 24 1 rdna-quant/imm s-sub, 24 0 rdna-quant/imm s-cmp-eq, l-again flow-scc0, ;

\ rdna-quant helper: dot with,.
: rdna-quant/dot-with,
    {: | l-decoder l-overlapped l-done :}
    ( decoder -- )
    to l-decoder 0 to l-overlapped 0 to l-done 10 0 rdna-quant/imm v-mov,
    gemv-load-policy@ gemv-load-auto = if
    flow-label to l-overlapped flow-label to l-done
    15 gemv-overlap-min-trips 1+ rdna-quant/imm s-cmp-lt, l-overlapped flow-scc0,
    l-decoder false rdna-quant/dot-loop, l-done flow-jump,
    l-overlapped flow-mark l-decoder true rdna-quant/dot-loop, l-done flow-mark
    else l-decoder gemv-load-overlap? rdna-quant/dot-loop, then
    10 13 14 wave-sum,
    5 12 rdna-quant/vv 18 v-mul-lo, 4 2 rdna-quant/imm 2 rdna-quant/shl, 5 5 rdna-quant/vv 4 rdna-quant/add,
    1 rdna-quant/imm 0 76 vopc, 26 wave-mask, 5 10 8 0 global-store-b32, rdna-quant/restore, ;

\ rdna-quant helper: dot,.
: rdna-quant/dot,
    ['] rdna-quant/value, rdna-quant/dot-with, ;

\ Buffer span checks prove the last byte before narrowing offsets to u32.
\ rdna-quant helper: span.
: rdna-quant/span
    {: | l-bytes l-rows l-pitch :}
    ( bytes rows pitch -- span )
    to l-pitch to l-rows to l-bytes l-bytes $100000000 > s" quantized row exceeds u32" ?err
    l-rows 1 > if l-pitch l-bytes < s" quantized rows overlap" ?err
    l-rows 1- $ffffffff l-pitch / > s" quantized row offset exceeds u32" ?err
    l-rows 1- l-pitch * l-bytes + else l-bytes then
    dup $100000000 > s" quantized span exceeds u32" ?err ;

\ rdna-quant helper: check buffer.
: rdna-quant/check-buffer
    {: | l-handle l-bytes l-alignment l-writable :}
    ( handle bytes alignment writable -- )
    to l-writable to l-alignment to l-bytes to l-handle l-handle gpu-access l-writable if 2 else 1 then and 0= s" quant buffer permission" ?err
    l-handle gpu-address l-bytes over > s" short quant buffer" ?err drop
    l-alignment 1- and s" quant buffer alignment" ?err ;

\ rdna-quant helper: disjoint.
: rdna-quant/disjoint
    {: | l-b l-bn l-a l-an :}
    ( a b -- )
    gpu-address rot gpu-address to l-an to l-a to l-bn to l-b
    l-a l-b l-bn + u< l-b l-a l-an + u< and s" quantized operands overlap" ?err ;

\ Compile or reselect a matching cached kernel's host policy. The caller owns
\ ELF storage and loads it through gpu-kernel before quant-run.
\ rdna-quant helper: quant select.
: quant-select
    ( format product? -- ) 0<> rdna-quant/product ! quant-kind? rdna-quant/kind ! ;

\ rdna-quant helper: quant code base.
: quant-code-base
    {: | l-done :}
    ( format product? -- elf bytes )
    quant-select 4 rdna-quant/weight-base ! reset-code flow-reset rdna-quant/arguments, flow-label to l-done
    3 13 s-cmp-lt, l-done flow-scc0,
    12 0 rdna-quant/imm s-cmp-eq, l-done flow-scc1,
    rdna-quant/product @ if 2 19 s-cmp-lt, l-done flow-scc0, rdna-quant/dot, else rdna-quant/decode, then
    l-done flow-mark wait-stores, endpgm, flow-resolve elf-defaults true elf-workgroup-y ! 32 elf-vgprs !
    code@ 128 make-code-object ;

\ rdna-quant helper: quant policy code base.
: quant-policy-code-base
    {: | l-format l-variant l-load-policy l-saved-load l-saved-packed :}
    ( format variant load-policy -- elf bytes )
    to l-load-policy to l-variant to l-format 0 to l-saved-load 0 to l-saved-packed
    gemv-load-policy@ to l-saved-load rdna-quant/decode-policy @ to l-saved-packed
    l-load-policy gemv-load-policy! l-variant 1 rshift quant-packed-policy!
    l-format l-variant 1 and quant-code-base
    l-saved-load gemv-load-policy! l-saved-packed quant-packed-policy! ;

\ rdna-quant helper: quant code.
: quant-code
    {: | l-format l-product? :}
    ( format product? -- elf bytes )
    to l-product? to l-format l-format l-product? quant-select
    l-format rdna-quant/decode-policy @ 2* l-product? if 1 or then
    gemv-load-policy@ 3 ['] quant-policy-code-base prepared-code ;

\ rdna-quant helper: quant shaped code.
: quant-shaped-code
    {: | l-format l-columns l-rows l-policy :}
    ( format K M -- elf bytes )
    to l-rows to l-columns to l-format 0 to l-policy gemv-load-policy@ to l-policy
    l-columns l-rows gemv-policy-for-shape gemv-load-policy!
    l-format true quant-code l-policy gemv-load-policy! ;

\ rdna-quant helper: quant buffers.
: quant-buffers
    ( a x y -- )
    rdna-quant/y-buffer ! rdna-quant/x-buffer ! rdna-quant/a-buffer ! rdna-quant/args drop
    rdna-quant/a-buffer @ 0 gpu-bind rdna-quant/y-buffer @ 16 gpu-bind
    rdna-quant/x-buffer @ ?dup if 8 gpu-bind else 8 gpu-unbind then ;

\ rdna-quant helper: quant unbind.
: quant-unbind
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind ;

\ rdna-quant helper: quant layout.
: quant-layout
    {: | l-k l-m l-n l-ap l-xp l-yp :}
    ( K M N A-pitch X-pitch Y-pitch -- )
    to l-yp to l-xp to l-ap to l-n to l-m to l-k
    l-k rdna-quant/u32? rdna-quant/args 48 + l! l-m rdna-quant/u32? rdna-quant/args 52 + l! l-n rdna-quant/u32? rdna-quant/args 96 + l!
    l-ap rdna-quant/u32? rdna-quant/args 64 + l! l-xp rdna-quant/u32? rdna-quant/args 100 + l! l-yp rdna-quant/u32? rdna-quant/args 72 + l! ;

\ rdna-quant helper: quant run.
: quant-run
    {: | l-block l-bytes :}
    48 rdna-quant/f@arg 0= 52 rdna-quant/f@arg 0= or rdna-quant/product @ if 96 rdna-quant/f@arg 0= or then if exit then
    rdna-quant/kind @ quant-block to l-bytes to l-block
    48 rdna-quant/f@arg l-block mod s" quantized rows require complete blocks" ?err
    64 rdna-quant/f@arg 1 and 72 rdna-quant/f@arg 3 and or s" quantized pitch alignment" ?err
    rdna-quant/a-buffer @ 48 rdna-quant/f@arg l-block / l-bytes * 52 rdna-quant/f@arg 64 rdna-quant/f@arg rdna-quant/span 2 false rdna-quant/check-buffer
    rdna-quant/a-buffer @ rdna-quant/y-buffer @ rdna-quant/disjoint
    rdna-quant/product @ if
    96 rdna-quant/f@arg $ffffffff 32 / > s" quantized grid exceeds u32" ?err
    100 rdna-quant/f@arg 3 and s" quantized vector pitch alignment" ?err
    rdna-quant/x-buffer @ 48 rdna-quant/f@arg 4 * 96 rdna-quant/f@arg 100 rdna-quant/f@arg rdna-quant/span 4 false rdna-quant/check-buffer
    rdna-quant/x-buffer @ rdna-quant/y-buffer @ rdna-quant/disjoint
    rdna-quant/y-buffer @ 52 rdna-quant/f@arg 4 * 96 rdna-quant/f@arg 72 rdna-quant/f@arg rdna-quant/span 4 true rdna-quant/check-buffer
    else rdna-quant/y-buffer @ 48 rdna-quant/f@arg 4 * 52 rdna-quant/f@arg 72 rdna-quant/f@arg rdna-quant/span 4 true rdna-quant/check-buffer then
    48 rdna-quant/f@arg 31 + 32 / dup rdna-quant/args 60 + l!
    rdna-quant/product @ if drop 96 rdna-quant/f@arg then 32 * 52 rdna-quant/f@arg gpu-dispatch ;

\ Grouped products use one workgroup-X per descriptor and one Y per row.
\ Descriptor: read-only matrix pointer, input pointer, output pointer, padding.
\ Pointers are 64-bit; only offsets inside each checked matrix/vector are u32.
\ rdna-quant helper: grouped kind?.
: grouped-kind?
    ( format -- format )
    dup 0= over 1 = or over 8 = or over 30 = or if exit then quant-kind? ;

\ rdna-quant helper: indexed load,.
: indexed-load,
    {: | l-target l-base l-index l-offset :}
    ( target base index offset -- )
    to l-offset to l-index to l-base to l-target
    $f4040000 l-target 6 lshift or l-base 2/ or d,
    l-index 25 lshift l-offset or d, ;

\ rdna-quant helper: grouped arguments,.
: grouped-arguments,
    22 0 0 s-load-b64,
    12 0 48 s-load-b32, 13 0 52 s-load-b32, 15 0 60 s-load-b32,
    16 0 64 s-load-b32, 19 0 96 s-load-b32,
    18 128 s-mov, 20 128 s-mov, 24 2 133 s-shl, wait-scalar,
    4 22 24 0 indexed-load, 6 22 24 8 indexed-load, 8 22 24 16 indexed-load,
    wait-scalar, 2 3 v-mov, 12 128 v-mov, ;

\ rdna-quant helper: grouped value,.
: grouped-value,
    rdna-quant/kind @ 0= rdna-quant/kind @ 1 = or rdna-quant/kind @ 30 = or if
    3 rdna-quant/kind @ 0= if 130 else 129 then 1 rdna-quant/shl,
    4 2 rdna-quant/vv 16 v-mul-lo, 3 3 rdna-quant/vv 4 rdna-quant/add,
    rdna-quant/kind @ 0= if 6 3 rdna-quant/weight-base @ 0 global-load-b32, wait-loads,
    else 6 3 rdna-quant/weight-base @ 0 global-load-u16, wait-loads,
    rdna-quant/kind @ 1 = if 6 6 cvt-f32-f16, else 6 6 cvt-f32-bf16, then then exit
    then
    rdna-quant/kind @ 8 = if
    3 5 rdna-quant/imm 1 rdna-quant/shr, 4 34 rdna-quant/integer, 3 3 rdna-quant/vv 4 rdna-quant/vv v-mul-lo,
    4 2 rdna-quant/vv 16 v-mul-lo, 3 3 rdna-quant/vv 4 rdna-quant/add,
    8 3 rdna-quant/weight-base @ 0 global-load-u16,
    4 31 rdna-quant/imm 1 rdna-quant/and, 4 4 rdna-quant/vv 3 rdna-quant/add, 11 4 rdna-quant/weight-base @ 2 global-load-i8,
    wait-loads, 8 8 cvt-f32-f16, 11 11 cvt-f32-i32, 6 11 8 rdna-fmul, exit
    then rdna-quant/value, ;

\ Paired dot: v10 gate sum, v25 up sum, v7 shared X. Existing decoders
\ use v3..24 and preserve both accumulators. All 32 lanes reduce both sums.
\ rdna-quant helper: paired loop,.
: paired-loop,
    {: | l-again :}
    ( -- )
    1 0 rdna-quant/vv v-mov, 10 128 v-mov, 25 128 v-mov, 24 15 s-mov,
    flow-label to l-again l-again flow-mark rdna-quant/mask,
    gemv-load-overlap? if rdna-quant/vector-load, then
    4 rdna-quant/weight-base ! grouped-value,
    gemv-load-overlap? 0= if rdna-quant/vector-load, then
    wait-loads, 10 6 7 10 false v-fma,
    28 rdna-quant/weight-base ! grouped-value, wait-loads, 25 6 7 25 false v-fma,
    4 rdna-quant/weight-base ! rdna-quant/restore,
    1 160 1 rdna-quant/add, 24 24 129 s-sub, 24 128 s-cmp-eq, l-again flow-scc0,
    10 13 14 wave-sum, 25 13 14 wave-sum,
    \ Exact tensor-swiglu sequence, with the same FP32 intermediate values.
    6 10 rdna-quant/vv v-mov, 8 25 rdna-quant/vv v-mov, 7 6 rdna-fnegate,
    7 7 9 rdna-exp, 7 242 7 3 vop2, 7 7 rdna-quant/vv 42 vop1,
    6 6 7 rdna-fmul, 6 6 8 rdna-fmul,
    5 130 2 rdna-quant/shl, 129 0 76 vopc, 26 wave-mask,
    5 6 8 0 global-store-b32, rdna-quant/restore, ;

\ Experimental trusted descriptor: gate W, X, output, up W (four u64).
\ Use only with checked/retained owners; not a general raw pointer API.
\ rdna-quant helper: grouped swiglu code base.
: grouped-swiglu-code-base
    {: | l-format l-load-policy l-packed-policy l-saved-load l-saved-packed l-done :}
    ( format load-policy packed-policy -- elf bytes )
    to l-packed-policy to l-load-policy to l-format 0 to l-saved-load 0 to l-saved-packed 0 to l-done
    gemv-load-policy@ to l-saved-load rdna-quant/decode-policy @ to l-saved-packed
    l-load-policy gemv-load-policy! l-packed-policy quant-packed-policy!
    l-format grouped-kind? rdna-quant/kind ! 4 rdna-quant/weight-base ! true rdna-quant/product !
    reset-code flow-reset grouped-arguments,
    28 22 24 24 indexed-load, wait-scalar,
    flow-label to l-done 3 13 s-cmp-lt, l-done flow-scc0,
    2 19 s-cmp-lt, l-done flow-scc0, 12 128 s-cmp-eq, l-done flow-scc1,
    paired-loop,
    l-done flow-mark wait-stores, endpgm, flow-resolve elf-defaults
    true elf-workgroup-y ! 32 elf-vgprs ! code@ 128 make-code-object
    l-saved-load gemv-load-policy! l-saved-packed quant-packed-policy! ;

\ rdna-quant helper: grouped swiglu code.
: grouped-swiglu-code
    ( format K M -- elf bytes )
    gemv-policy-for-shape rdna-quant/decode-policy @ 3 ['] grouped-swiglu-code-base prepared-code ;

\ Two whole waves per row preserve independent Gate/Up dot products. They
\ exchange only final sums through eight workgroup-local bytes. v25 retains
\ wave ID, v27 the LDS address. Both waves rendezvous before either may exit.
\ rdna-quant helper: paired dual loop,.
: rdna-quant/paired-dual-loop,
    {: | l-gate l-done :}
    0 to l-gate 0 to l-done
    flow-label to l-gate flow-label to l-done
    25 133 0 rdna-quant/shr, 0 159 0 rdna-quant/and,
    128 25 74 vopc, 26 wave-mask, l-gate flow-scc1,
    4 28 s-mov, 5 29 s-mov,
    l-gate flow-mark rdna-quant/restore,
    10 128 v-mov, ['] grouped-value, gemv-load-overlap? rdna-quant/dot-loop,
    10 13 14 wave-sum,
    27 130 25 rdna-quant/shl, 129 0 76 vopc, 26 wave-mask,
    27 10 0 ds-store-b32, rdna-quant/restore, lds-barrier,
    128 25 74 vopc, 26 wave-mask, l-done flow-execz,
    27 128 v-mov, 6 27 0 ds-load-b32, 8 27 4 ds-load-b32, wait-scalar,
    7 6 rdna-fnegate, 7 7 9 rdna-exp,
    7 242 7 3 vop2, 7 7 rdna-quant/vv 42 vop1,
    6 6 7 rdna-fmul, 6 6 8 rdna-fmul,
    5 130 2 rdna-quant/shl, 129 0 76 vopc, 27 wave-mask,
    5 6 8 0 global-store-b32, 27 wave-restore,
    l-done flow-mark ;

\ rdna-quant helper: grouped swiglu dual code base.
: grouped-swiglu-dual-code-base
    {: | l-format l-load-policy l-packed-policy l-saved-load l-saved-packed l-done :}
    ( format load-policy packed-policy -- elf bytes )
    to l-packed-policy to l-load-policy to l-format 0 to l-saved-load 0 to l-saved-packed 0 to l-done
    gemv-load-policy@ to l-saved-load rdna-quant/decode-policy @ to l-saved-packed
    l-load-policy gemv-load-policy! l-packed-policy quant-packed-policy!
    l-format grouped-kind? rdna-quant/kind ! 4 rdna-quant/weight-base ! true rdna-quant/product !
    reset-code flow-reset grouped-arguments,
    28 22 24 24 indexed-load, wait-scalar,
    flow-label to l-done 3 13 s-cmp-lt, l-done flow-scc0,
    2 19 s-cmp-lt, l-done flow-scc0, 12 128 s-cmp-eq, l-done flow-scc1,
    rdna-quant/paired-dual-loop,
    l-done flow-mark wait-stores, endpgm, flow-resolve elf-defaults
    true elf-workgroup-y ! 32 elf-vgprs ! 8 elf-lds-bytes !
    code@ 128 make-code-object
    l-saved-load gemv-load-policy! l-saved-packed quant-packed-policy! ;

\ rdna-quant helper: grouped swiglu dual code.
: grouped-swiglu-dual-code
    ( format K M -- elf bytes )
    gemv-policy-for-shape rdna-quant/decode-policy @ 3 ['] grouped-swiglu-dual-code-base prepared-code ;

\ Same checked descriptor/layout as grouped-gemv-launch, two waves per row.
\ rdna-quant helper: grouped swiglu dual launch.
: grouped-swiglu-dual-launch
    {: | l-descriptors l-k l-m l-pitch l-groups :}
    ( descriptors K M row-pitch groups -- )
    to l-groups to l-pitch to l-m to l-k to l-descriptors
    l-groups 1 4097 within 0= s" invalid grouped product count" ?err
    l-k 0> l-m 0> and 0= s" empty grouped product" ?err
    l-descriptors l-groups 32 * 8 false rdna-quant/check-buffer
    l-k rdna-quant/u32? rdna-quant/args 48 + l! l-m rdna-quant/u32? rdna-quant/args 52 + l!
    l-k 31 + 32 / rdna-quant/args 60 + l! l-pitch rdna-quant/u32? rdna-quant/args 64 + l!
    0 rdna-quant/args 72 + l! l-groups rdna-quant/args 96 + l! 0 rdna-quant/args 100 + l!
    l-descriptors 0 gpu-bind l-groups 64 * l-m 64 gpu-dispatch-group ;

\ Storage for projection x.
create rdna-quant/projection-x

7 , 28 , 29 , 30 ,

\ Storage for projection sums.
create rdna-quant/projection-sums

10 , 25 , 26 , 27 ,

\ rdna-quant helper: projection loop,.
: rdna-quant/projection-loop,
    {: | l-again :}
    0 to l-again
    4 0 do rdna-quant/projection-sums i cells + @ 128 v-mov, loop
    1 0 rdna-quant/vv v-mov, 24 15 s-mov, flow-label to l-again l-again flow-mark rdna-quant/mask,
    \ Four independent prompt vectors share each exact decoded W value.
    \ Issue X first; decoder waits also complete these global loads.
    4 0 do
    rdna-quant/projection-x i cells + @ 128 v-mov,
    31 i rdna-quant/imm 12 rdna-quant/add, 19 31 v-index-below, 27 wave-mask,
    4 130 1 rdna-quant/shl, 23 31 rdna-quant/vv 20 v-mul-lo, 4 4 rdna-quant/vv 23 rdna-quant/add,
    rdna-quant/projection-x i cells + @ 4 6 0 global-load-b32, 27 wave-restore,
    loop
    grouped-value, wait-loads,
    4 0 do rdna-quant/projection-sums i cells + @ 6 rdna-quant/projection-x i cells + @
    rdna-quant/projection-sums i cells + @ false v-fma, loop
    rdna-quant/restore, 1 160 1 rdna-quant/add, 24 24 129 s-sub, 24 128 s-cmp-eq, l-again flow-scc0,
    4 0 do
    rdna-quant/projection-sums i cells + @ 13 14 wave-sum,
    31 i rdna-quant/imm 12 rdna-quant/add, 19 31 v-index-below, 26 wave-mask,
    129 0 76 vopc, 27 wave-mask,
    5 31 rdna-quant/vv 18 v-mul-lo, 4 130 2 rdna-quant/shl, 5 5 rdna-quant/vv 4 rdna-quant/add,
    5 rdna-quant/projection-sums i cells + @ 8 0 global-store-b32,
    27 wave-restore, rdna-quant/restore,
    loop ;

\ rdna-quant helper: projection row bytes.
: rdna-quant/projection-row-bytes
    {: | l-k l-format l-elements l-bytes :}
    ( K format -- bytes alignment )
    to l-format to l-k 0 to l-elements 0 to l-bytes
    l-format 0= if l-k 4 * 4 exit then
    l-format 1 = l-format 30 = or if l-k 2* 2 exit then
    l-format 8 = if 32 34 else l-format quant-block then to l-bytes to l-elements
    l-k l-elements mod s" incomplete projection quant block" ?err l-k l-elements / l-bytes * 2 ;

\ FP32 Y[N,M] = X[N,K] * transpose(W[M,K]); four vectors per wave.
\ Original lane FMA sequence and reduction tree are preserved independently.
\ rdna-quant helper: projection code base.
: projection-code-base
    {: | l-format l-load-policy l-packed-policy l-saved-packed l-done :}
    ( format load-policy packed-policy -- elf bytes )
    to l-packed-policy to l-load-policy to l-format 0 to l-saved-packed 0 to l-done
    rdna-quant/decode-policy @ to l-saved-packed l-packed-policy quant-packed-policy!
    l-format grouped-kind? rdna-quant/kind ! 4 rdna-quant/weight-base ! true rdna-quant/product !
    reset-code flow-reset rdna-quant/arguments,
    22 2 130 s-shl, 12 22 v-mov,
    flow-label to l-done 3 13 s-cmp-lt, l-done flow-scc0,
    22 19 s-cmp-lt, l-done flow-scc0, 15 128 s-cmp-eq, l-done flow-scc1,
    rdna-quant/projection-loop,
    l-done flow-mark wait-stores, endpgm, flow-resolve elf-defaults
    true elf-workgroup-y ! 32 elf-vgprs ! code@ 128 make-code-object
    l-saved-packed quant-packed-policy! ;

\ rdna-quant helper: projection code.
: projection-code
    {: | l-format l-k l-m :}
    ( format K M -- elf bytes )
    to l-m to l-k to l-format l-format grouped-kind? rdna-quant/kind ! true rdna-quant/product !
    l-format l-k l-m gemv-policy-for-shape rdna-quant/decode-policy @ 3 ['] projection-code-base prepared-code ;

\ Uses quant-buffers and quant-layout, with checks for all eight storage types.
\ rdna-quant helper: projection run.
: projection-run
    {: | l-rowbytes l-alignment :}
    48 rdna-quant/f@arg 0= 52 rdna-quant/f@arg 0= or 96 rdna-quant/f@arg 0= or if exit then
    48 rdna-quant/f@arg rdna-quant/kind @ rdna-quant/projection-row-bytes to l-alignment to l-rowbytes
    64 rdna-quant/f@arg l-alignment 1- and 100 rdna-quant/f@arg 3 and or 72 rdna-quant/f@arg 3 and or
    s" projection pitch alignment" ?err
    rdna-quant/a-buffer @ l-rowbytes 52 rdna-quant/f@arg 64 rdna-quant/f@arg rdna-quant/span l-alignment false rdna-quant/check-buffer
    rdna-quant/x-buffer @ 48 rdna-quant/f@arg 4 * 96 rdna-quant/f@arg 100 rdna-quant/f@arg rdna-quant/span 4 false rdna-quant/check-buffer
    rdna-quant/y-buffer @ 52 rdna-quant/f@arg 4 * 96 rdna-quant/f@arg 72 rdna-quant/f@arg rdna-quant/span 4 true rdna-quant/check-buffer
    rdna-quant/a-buffer @ rdna-quant/y-buffer @ rdna-quant/disjoint rdna-quant/x-buffer @ rdna-quant/y-buffer @ rdna-quant/disjoint
    96 rdna-quant/f@arg 3 + 4 / 32 * $ffffffff > s" projection grid exceeds u32" ?err
    48 rdna-quant/f@arg 31 + 32 / rdna-quant/args 60 + l!
    96 rdna-quant/f@arg 3 + 4 / 32 * 52 rdna-quant/f@arg gpu-dispatch ;

\ rdna-quant helper: grouped gemv code base.
: grouped-gemv-code-base
    {: | l-done :}
    ( format -- elf bytes )
    grouped-kind? rdna-quant/kind ! true rdna-quant/product ! 4 rdna-quant/weight-base ! reset-code flow-reset grouped-arguments,
    flow-label to l-done 3 13 s-cmp-lt, l-done flow-scc0,
    2 19 s-cmp-lt, l-done flow-scc0, 12 128 s-cmp-eq, l-done flow-scc1,
    ['] grouped-value, rdna-quant/dot-with,
    l-done flow-mark wait-stores, endpgm, flow-resolve elf-defaults true elf-workgroup-y ! 32 elf-vgprs !
    code@ 128 make-code-object ;

\ rdna-quant helper: grouped policy code base.
: grouped-policy-code-base
    {: | l-format l-load-policy l-packed-policy l-saved-load l-saved-packed :}
    ( format load-policy packed-policy -- elf bytes )
    to l-packed-policy to l-load-policy to l-format 0 to l-saved-load 0 to l-saved-packed
    gemv-load-policy@ to l-saved-load rdna-quant/decode-policy @ to l-saved-packed
    l-load-policy gemv-load-policy! l-packed-policy quant-packed-policy!
    l-format grouped-gemv-code-base
    l-saved-load gemv-load-policy! l-saved-packed quant-packed-policy! ;

\ rdna-quant helper: grouped gemv code.
: grouped-gemv-code
    ( format -- elf bytes )
    dup grouped-kind? rdna-quant/kind ! gemv-load-policy@ rdna-quant/decode-policy @ 3 ['] grouped-policy-code-base prepared-code ;

\ rdna-quant helper: grouped gemv shaped code.
: grouped-gemv-shaped-code
    {: | l-format l-columns l-rows l-policy :}
    ( format K M -- elf bytes )
    to l-rows to l-columns to l-format 0 to l-policy gemv-load-policy@ to l-policy
    l-columns l-rows gemv-policy-for-shape gemv-load-policy!
    l-format grouped-gemv-code l-policy gemv-load-policy! ;

\ rdna-quant helper: grouped gemv launch.
: grouped-gemv-launch
    {: | l-descriptors l-k l-m l-pitch l-groups :}
    ( descriptors K M row-pitch groups -- )
    to l-groups to l-pitch to l-m to l-k to l-descriptors
    l-groups 1 4097 within 0= s" invalid grouped product count" ?err
    l-k 0> l-m 0> and 0= s" empty grouped product" ?err
    l-descriptors l-groups 32 * 8 false rdna-quant/check-buffer
    l-k rdna-quant/u32? rdna-quant/args 48 + l! l-m rdna-quant/u32? rdna-quant/args 52 + l!
    l-k 31 + 32 / rdna-quant/args 60 + l! l-pitch rdna-quant/u32? rdna-quant/args 64 + l!
    0 rdna-quant/args 72 + l! l-groups rdna-quant/args 96 + l! 0 rdna-quant/args 100 + l!
    l-descriptors 0 gpu-bind l-groups 32 * l-m gpu-dispatch ;

