\ Firth port of rdna35/rdna_rope.f.
\ Adjacent-pair (ggml NORMAL) RoPE, independent of the model/GGUF parser.
\ Load asm/scalar/flow/math/memory/ELF/HSA/tensor_host before this module.
\ Storage for source.
variable rdna-rope/source

\ Discard process-local runtime state in saved images.
rdna-rope/source cell volatile

\ Storage for table.
variable rdna-rope/table

\ Discard process-local runtime state in saved images.
rdna-rope/table cell volatile

\ Storage for output.
variable rdna-rope/output

\ Discard process-local runtime state in saved images.
rdna-rope/output cell volatile

\ Storage for dimension.
variable rdna-rope/dimension

\ Discard process-local runtime state in saved images.
rdna-rope/dimension cell volatile

\ Storage for heads.
variable rdna-rope/heads

\ Discard process-local runtime state in saved images.
rdna-rope/heads cell volatile

\ Storage for input pitch.
variable rdna-rope/input-pitch

\ Discard process-local runtime state in saved images.
rdna-rope/input-pitch cell volatile

\ Storage for output pitch.
variable rdna-rope/output-pitch

\ Discard process-local runtime state in saved images.
rdna-rope/output-pitch cell volatile

\ Storage for rounded.
create rdna-rope/rounded 8 allot
rdna-rope/rounded here over - volatile

\ Storage for theta.
fvariable rdna-rope/theta

\ Discard process-local runtime state in saved images.
rdna-rope/theta cell volatile

\ Storage for theta step.
fvariable rdna-rope/theta-step

\ Discard process-local runtime state in saved images.
rdna-rope/theta-step cell volatile

\ Storage for base value.
fvariable rdna-rope/base-value

\ Discard process-local runtime state in saved images.
rdna-rope/base-value cell volatile

\ rdna-rope helper: f32.
: rdna-rope/f32
    ( -- ) ( F: x -- rounded-x ) rdna-rope/rounded sf! rdna-rope/rounded sf@ ;

\ rdna-rope helper: extent.
: rdna-rope/extent
    {: | l-pitch :}
    ( pitch -- bytes )
    to l-pitch
    l-pitch rdna-rope/dimension @ 4 * < l-pitch 3 and or s" invalid RoPE row pitch" ?err
    rdna-rope/heads @ l-pitch tensor-byte-product ;

\ rdna-rope helper: check shape.
: rdna-rope/check-shape
    rdna-rope/dimension @ 2 257 within rdna-rope/dimension @ 1 and 0= and 0= s" RoPE dimension must be even, 2..256" ?err
    rdna-rope/heads @ tensor-count? drop ;

\ rdna-rope helper: pairs mask,.
: rdna-rope/pairs-mask,
    12 1 v-index-below, 26 wave-mask, ;

\ Prepare one position's cos/sin pairs in a GPU-visible table, shared by Q/K.
\ factors=0 means no scaling; otherwise factors is a readable FP32 GPU handle
\ with dimension/2 positive normal values (e.g. GGUF rope_freqs.weight).
\ Match ggml's FP32 theta recurrence/division, then evaluate host Forth trig.
\ The small host table avoids the graphics trig helper's large-angle reduction.
\ rdna-rope helper: rope table!.
: rope-table!
    {: | l-dest l-factors l-position l-dim :}
    ( table factors position rotary-dimension -- ) ( F: base -- )
    to l-dim to l-position to l-factors to l-dest
    rdna-rope/base-value f!
    l-dim 2 257 within l-dim 1 and 0= and 0= s" invalid RoPE table dimension" ?err
    l-position 0 $80000000 within 0= s" invalid RoPE position" ?err
    rdna-rope/base-value f@ rdna-rope/rounded sf! rdna-rope/rounded u32-field@ tensor-positive-f32? 0= s" invalid RoPE base" ?err
    rdna-rope/base-value f@ 1e0 f<= s" RoPE base must exceed one" ?err
    l-dest l-dim 4 * true tensor-buffer-check
    l-factors if
    l-factors l-dim 2/ 4 * false tensor-buffer-check
    l-factors l-dest tensor-disjoint
    l-dim 2/ 0 do l-factors gpu-host drop i 4 * + u32-field@ tensor-positive-f32? 0=
    s" RoPE factors must be positive finite normal FP32" ?err loop
    then
    rdna-rope/base-value f@ fln -2e0 f* l-dim s>f f/ fexp rdna-rope/f32 rdna-rope/theta-step f!
    l-position s>f rdna-rope/f32 rdna-rope/theta f!
    l-dim 2/ 0 do
    rdna-rope/theta f@ l-factors if l-factors gpu-host drop i 4 * + sf@ f/ rdna-rope/f32 then
    fdup fcos l-dest gpu-host drop i 8 * + sf!
    fsin l-dest gpu-host drop i 8 * + 4 + sf!
    rdna-rope/theta f@ rdna-rope/theta-step f@ f* rdna-rope/f32 rdna-rope/theta f!
    loop ;

\ Full-head rotation; no partial rotary prefix or NEOX pairing is implied.
\ rdna-rope helper: rope layout.
: rope-layout
    ( head-dimension head-count source-pitch result-pitch -- )
    rdna-rope/output-pitch ! rdna-rope/input-pitch ! rdna-rope/heads ! rdna-rope/dimension ! rdna-rope/check-shape ;

\ rdna-rope helper: rope buffers.
: rope-buffers
    ( input coefficients result -- )
    rdna-rope/output ! rdna-rope/table ! rdna-rope/source !
    rdna-rope/source @ 0 gpu-bind rdna-rope/table @ 8 gpu-bind rdna-rope/output @ 16 gpu-bind ;

\ s[4:5]=input, s[6:7]=coefficients, s[8:9]=output; s12=pair count,
\ s13=head count, s16/18=input/output byte pitch. v0=lane,v1=pair,v2=head,
\ v3=input offset,v4=table offset,v5=output offset; v6/7=a/b,v8/9=cos/sin,
\ v10=product scratch,v11/12=rotated pair. All pair loads precede stores,
\ so exact input/output alias with identical pitches is safe.
\ rdna-rope helper: rope code.
: rope-code
    {: | l-done :}
    ( -- elf bytes )
    reset-code flow-reset flow-label to l-done
    10 2 133 s-shl, 11 3 s-mov,
    1 10 0 37 vop2, 2 11 v-mov,
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64,
    12 0 48 s-load-b32, 13 0 52 s-load-b32,
    16 0 64 s-load-b32, 18 0 72 s-load-b32, wait-scalar,
    11 13 s-cmp-lt, l-done flow-scc0,
    rdna-rope/pairs-mask,
    4 131 1 24 vop2,
    \ Pair index * 8 = coefficient byte address.
    3 258 16 v-mul-lo, 3 260 3 37 vop2,
    5 258 18 v-mul-lo, 5 260 5 37 vop2,
    6 3 4 0 global-load-b32, 7 3 4 4 global-load-b32,
    8 4 6 0 global-load-b32, 9 4 6 4 global-load-b32, wait-loads,
    10 6 8 rdna-fmul, 11 7 9 10 true v-fma,
    \ a*cos - b*sin.
    10 7 8 rdna-fmul, 12 6 9 10 false v-fma,
    \ a*sin + b*cos.
    5 11 8 0 global-store-b32, 5 12 8 4 global-store-b32,
    26 wave-restore,
    l-done flow-mark wait-stores, endpgm, flow-resolve
    elf-defaults 16 elf-vgprs ! true elf-workgroup-y ! code@ 128 make-code-object ;

\ Validate the complete accessed rows and conservative aliases before dispatch.
\ Coefficients are always disjoint from output. Different input/output handles
\ may alias only the exact same GPU span with the same pitch.
\ rdna-rope helper: rope run.
: rope-run
    ( -- )
    gpu-argument-bytes 128 <> s" RoPE requires a 128-byte context" ?err rdna-rope/check-shape
    rdna-rope/source @ rdna-rope/input-pitch @ rdna-rope/extent false tensor-buffer-check
    rdna-rope/output @ rdna-rope/output-pitch @ rdna-rope/extent true tensor-buffer-check
    rdna-rope/table @ rdna-rope/dimension @ 4 * false tensor-buffer-check rdna-rope/table @ rdna-rope/output @ tensor-disjoint
    rdna-rope/source @ rdna-rope/output @ tensor-overlap? if
    rdna-rope/source @ gpu-address rdna-rope/output @ gpu-address d= 0=
    rdna-rope/input-pitch @ rdna-rope/output-pitch @ <> or s" unsafe RoPE input/output alias" ?err then
    rdna-rope/dimension @ 2/ gpu-arguments 48 + l! rdna-rope/heads @ gpu-arguments 52 + l!
    rdna-rope/input-pitch @ gpu-arguments 64 + l! rdna-rope/output-pitch @ gpu-arguments 72 + l!
    rdna-rope/dimension @ 2/ 31 + 32 / 32 * rdna-rope/heads @ gpu-dispatch ;

