\ Firth port of rdna35/rdna_imrope.f.
\ Partial interleaved multi-axis RoPE. Separate from full adjacent-pair RoPE.
\ Requires asm/scalar/flow/math/memory/ELF/HSA/tensor_host. Serial host tables.
\ ABI: A/table/Y=0/8/16; width=48,pairs=56,copy-trips=60; Ap/Yp=64/72; pair-trips=80.
\ Storage for input.
variable rdna-imrope/input

\ Discard process-local runtime state in saved images.
rdna-imrope/input cell volatile

\ Storage for coefficients.
variable rdna-imrope/coefficients

\ Discard process-local runtime state in saved images.
rdna-imrope/coefficients cell volatile

\ Storage for result.
variable rdna-imrope/result

\ Discard process-local runtime state in saved images.
rdna-imrope/result cell volatile

\ Storage for width.
variable rdna-imrope/width

\ Discard process-local runtime state in saved images.
rdna-imrope/width cell volatile

\ Storage for rotary.
variable rdna-imrope/rotary

\ Discard process-local runtime state in saved images.
rdna-imrope/rotary cell volatile

\ Storage for heads.
variable rdna-imrope/heads

\ Discard process-local runtime state in saved images.
rdna-imrope/heads cell volatile

\ Storage for ap.
variable rdna-imrope/ap

\ Discard process-local runtime state in saved images.
rdna-imrope/ap cell volatile

\ Storage for yp.
variable rdna-imrope/yp

\ Discard process-local runtime state in saved images.
rdna-imrope/yp cell volatile

\ Storage for rounded.
create rdna-imrope/rounded 4 allot
rdna-imrope/rounded here over - volatile

\ Storage for angles.
create rdna-imrope/angles 4 floats allot
rdna-imrope/angles here over - volatile

\ Storage for step.
fvariable rdna-imrope/step

\ Discard process-local runtime state in saved images.
rdna-imrope/step cell volatile

\ Storage for base.
fvariable rdna-imrope/base

\ Discard process-local runtime state in saved images.
rdna-imrope/base cell volatile

\ rdna-imrope helper: f32.
: rdna-imrope/f32
    rdna-imrope/rounded sf! rdna-imrope/rounded sf@ ;

\ rdna-imrope helper: vv.
: rdna-imrope/vv
    256 + ;

\ rdna-imrope helper: imm.
: rdna-imrope/imm
    128 + ;

\ rdna-imrope helper: arg.
: rdna-imrope/arg
    gpu-arguments + ;

\ rdna-imrope helper: shape.
: rdna-imrope/shape
    rdna-imrope/width @ tensor-count? drop rdna-imrope/heads @ tensor-count? drop
    rdna-imrope/rotary @ 2 257 within rdna-imrope/rotary @ 1 and 0= and rdna-imrope/rotary @ rdna-imrope/width @ <= and
    0= s" invalid partial RoPE dimensions" ?err ;

\ rdna-imrope helper: extent.
: rdna-imrope/extent
    ( pitch -- bytes )
    dup rdna-imrope/width @ 4 tensor-byte-product < over 3 and or s" invalid IMRoPE pitch" ?err
    rdna-imrope/heads @ 1 > if rdna-imrope/heads @ 1- swap tensor-byte-product rdna-imrope/width @ 4 * + else drop rdna-imrope/width @ 4 * then
    dup $100000000 > s" IMRoPE span exceeds u32" ?err ;

\ rdna-imrope helper: mask,.
: rdna-imrope/mask,
    12 1 v-index-below, 26 wave-mask, ;

\ rdna-imrope helper: restore,.
: rdna-imrope/restore,
    26 wave-restore, ;

\ rdna-imrope helper: loop start,.
: rdna-imrope/loop-start,
    1 0 rdna-imrope/vv v-mov, 24 15 s-mov, flow-label dup flow-mark ;

\ rdna-imrope helper: loop end,.
: rdna-imrope/loop-end,
    1 32 rdna-imrope/imm 1 37 vop2, 24 24 1 rdna-imrope/imm s-sub, 24 0 rdna-imrope/imm s-cmp-eq, flow-scc0, ;

\ Interleave T/H/W sectors, then use the extra axis for remaining sectors.
\ rdna-imrope helper: axis.
: rdna-imrope/axis
    {: | l-i l-sections :}
    ( index sections -- axis )
    to l-sections to l-i l-i 3 mod case
    0 of l-i l-sections @ 3 * < if 0 else 3 then endof
    1 of l-i l-sections cell+ @ 3 * < if 1 else 3 then endof
    2 of l-i l-sections 2 cells + @ 3 * < if 2 else 3 then endof
    endcase ;

\ positions/sections each point at four host cells. Tables contain cos/sin
\ pairs for rotary/2 frequencies. All four theta recurrences advance together,
\ matching GGML IMROPE; text uses equal T/H/W/extra position IDs.
\ rdna-imrope helper: imrope table!.
: imrope-table!
    {: | l-table l-positions l-sections l-dim l-total :}
    ( table positions sections rotary-dimension -- ) ( F: base -- )
    to l-dim to l-sections to l-positions to l-table 0 to l-total rdna-imrope/base f!
    l-dim 2 257 within l-dim 1 and 0= and 0= s" invalid IMRoPE table dimension" ?err
    rdna-imrope/base f@ rdna-imrope/rounded sf! rdna-imrope/rounded u32-field@ tensor-positive-f32? 0= rdna-imrope/base f@ 1e0 f<= or s" invalid IMRoPE base" ?err
    0 to l-total 4 0 do l-sections i cells + @ dup 0 l-dim 2/ 1+ within 0= s" invalid IMRoPE section" ?err l-total + to l-total
    l-positions i cells + @ dup 0 $80000000 within 0= s" invalid IMRoPE position" ?err
    s>f rdna-imrope/f32 rdna-imrope/angles i floats + f!
    loop l-total l-dim 2/ <> s" IMRoPE sections must sum to rotary/2" ?err
    l-table l-dim 4 * true tensor-buffer-check
    rdna-imrope/base f@ fln -2e0 f* l-dim s>f f/ fexp rdna-imrope/f32 rdna-imrope/step f!
    l-dim 2/ 0 do
    i l-sections rdna-imrope/axis floats rdna-imrope/angles + f@ fdup fcos l-table gpu-host drop i 8 * + sf!
    fsin l-table gpu-host drop i 8 * + 4 + sf!
    4 0 do rdna-imrope/angles i floats + dup f@ rdna-imrope/step f@ f* rdna-imrope/f32 f! loop
    loop ;

\ rdna-imrope helper: imrope layout.
: imrope-layout
    ( head-width rotary-width head-count input-pitch output-pitch -- )
    rdna-imrope/yp ! rdna-imrope/ap ! rdna-imrope/heads ! rdna-imrope/rotary ! rdna-imrope/width ! rdna-imrope/shape ;

\ rdna-imrope helper: imrope buffers.
: imrope-buffers
    ( source table output -- )
    rdna-imrope/result ! rdna-imrope/coefficients ! rdna-imrope/input ! rdna-imrope/input @ 0 gpu-bind rdna-imrope/coefficients @ 8 gpu-bind rdna-imrope/result @ 16 gpu-bind ;

\ rdna-imrope helper: imrope unbind.
: imrope-unbind
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind ;

\ One wave per head first copies all channels, then rotates the prefix with
\ NEOX pairing (i,i+rotary/2). Keeping both phases in one wave permits exact
\ in-place use without races between the copied and rotated halves.
\ v1=column/pair; v2=head; v3/5=source/output offset; v4=coefficient offset;
\ v6/7=pair; v8/9=cos/sin; v10=product; v11/12=rotated outputs; v14=half bytes.
\ rdna-imrope helper: imrope code base.
: imrope-code-base
    ( -- elf n )
    reset-code flow-reset 2 3 v-mov,
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64,
    12 0 48 s-load-b32, 15 0 60 s-load-b32, 14 0 56 s-load-b32,
    16 0 64 s-load-b32, 18 0 72 s-load-b32, wait-scalar,
    rdna-imrope/loop-start, rdna-imrope/mask,
    4 2 rdna-imrope/imm 1 24 vop2, 3 2 rdna-imrope/vv 16 v-mul-lo, 3 3 rdna-imrope/vv 4 37 vop2,
    5 2 rdna-imrope/vv 18 v-mul-lo, 5 5 rdna-imrope/vv 4 37 vop2,
    6 3 4 0 global-load-b32, wait-loads, 5 6 8 0 global-store-b32,
    rdna-imrope/restore, rdna-imrope/loop-end, wait-stores,
    12 14 s-mov, 15 0 80 s-load-b32, wait-scalar,
    14 14 v-mov, 14 2 rdna-imrope/imm 14 24 vop2,
    rdna-imrope/loop-start, rdna-imrope/mask,
    4 2 rdna-imrope/imm 1 24 vop2, 3 2 rdna-imrope/vv 16 v-mul-lo, 3 3 rdna-imrope/vv 4 37 vop2,
    5 2 rdna-imrope/vv 18 v-mul-lo, 5 5 rdna-imrope/vv 4 37 vop2,
    6 3 4 0 global-load-b32,
    4 3 rdna-imrope/vv 14 37 vop2, 7 4 4 0 global-load-b32,
    4 3 rdna-imrope/imm 1 24 vop2, 8 4 6 0 global-load-b32, 9 4 6 4 global-load-b32, wait-loads,
    10 6 8 rdna-fmul, 11 7 9 10 true v-fma,
    10 7 8 rdna-fmul, 12 6 9 10 false v-fma,
    5 11 8 0 global-store-b32, 4 5 rdna-imrope/vv 14 37 vop2, 4 12 8 0 global-store-b32,
    rdna-imrope/restore, rdna-imrope/loop-end, wait-stores, endpgm, flow-resolve elf-defaults 16 elf-vgprs !
    true elf-workgroup-y ! code@ 128 make-code-object ;

\ rdna-imrope helper: imrope code.
: imrope-code
    ( -- elf bytes ) 0 0 0 0 ['] imrope-code-base prepared-code ;

\ rdna-imrope helper: imrope run.
: imrope-run
    gpu-argument-bytes 128 <> s" IMRoPE needs 128-byte arguments" ?err rdna-imrope/shape
    rdna-imrope/input @ rdna-imrope/ap @ rdna-imrope/extent false tensor-buffer-check rdna-imrope/result @ rdna-imrope/yp @ rdna-imrope/extent true tensor-buffer-check
    rdna-imrope/coefficients @ rdna-imrope/rotary @ 4 * false tensor-buffer-check rdna-imrope/coefficients @ rdna-imrope/result @ tensor-disjoint
    rdna-imrope/input @ rdna-imrope/result @ tensor-overlap? if rdna-imrope/input @ gpu-address rdna-imrope/result @ gpu-address d= 0=
    rdna-imrope/ap @ rdna-imrope/yp @ <> or s" unsafe IMRoPE alias" ?err then
    rdna-imrope/width @ 48 rdna-imrope/arg l! rdna-imrope/width @ 31 + 32 / 60 rdna-imrope/arg l! rdna-imrope/rotary @ 2/ 56 rdna-imrope/arg l! rdna-imrope/rotary @ 2/ 31 + 32 / 80 rdna-imrope/arg l!
    rdna-imrope/ap @ 64 rdna-imrope/arg l! rdna-imrope/yp @ 72 rdna-imrope/arg l! 32 rdna-imrope/heads @ gpu-dispatch ;

