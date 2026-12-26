\ Slug coverage kernels as gfx1151 machine code. Load rdna_asm.f, rdna_scalar.f,
\ rdna_flow.f, rdna_math.f, and rdna/elf.f first. One wave32 lane is one pixel
\ of a 256-wide image. The coverage math follows Eric Lengyel's Slug.

\ Convert an unsigned VGPR to f32.

: v-cvt-f32-u32, ( dst src -- )
    vgpr? 256 + 6 vop1, ;

\ Convert an f32 VGPR to unsigned.

: v-cvt-u32-f32, ( dst src -- )
    vgpr? 256 + 7 vop1, ;

\ Minimum of two f32 VGPRs.

: fmin, ( dst a b -- )
    >r vgpr? 256 + r> 15 vop2, ;

\ Maximum of two f32 VGPRs.

: fmax, ( dst a b -- )
    >r vgpr? 256 + r> 16 vop2, ;

\ Saturate an f32 VGPR to 0..1. v40 is 0 and v42 is 1.

: sat, ( dst src -- )
    {: d s :}
    d s 40 fmax,
    d d 42 fmin, ;

create fb 4 allot

\ Bit pattern of an f32 literal.

: fbits ( F: r -- u )
    fb sf!
    fb l@ ;

\ Optical weight sat(1 - 2|src|) * eligibility, folded into w by max.
\ v31 is scratch. v43 is 2. v42 is 1. v39 is the lane predicate.

: wterm, ( w src r -- )
    {: w src r :}
    31 src rdna-fabs,
    31 31 43 rdna-fmul,
    31 42 31 rdna-fsub,
    31 31 sat,
    31 31 r rdna-fmul,
    31 31 39 rdna-fmul,
    w w 31 fmax, ;

\ Horizontal ray. Signed coverage lands in v10 and the weight in v48.

: horiz, ( -- )
    31 16 43 rdna-fmul, 20 14 31 rdna-fsub, 20 20 18 rdna-fadd,
    21 14 16 rdna-fsub,
    31 21 21 rdna-fmul, 33 20 14 rdna-fmul, 31 31 33 rdna-fsub,
    31 31 40 fmax, 22 31 rdna-sqrt,
    31 20 20 rdna-fmul, 31 31 44 rdna-fadd, 23 20 31 33 rdna-fdiv,
    31 21 22 rdna-fsub, 24 31 23 rdna-fmul,
    31 21 22 rdna-fadd, 25 31 23 rdna-fmul,
    31 15 43 rdna-fmul, 26 13 31 rdna-fsub, 26 26 17 rdna-fadd,
    27 13 15 rdna-fsub,
    31 26 24 rdna-fmul, 33 27 43 rdna-fmul, 31 31 33 rdna-fsub,
    31 31 24 rdna-fmul, 28 31 13 rdna-fadd,
    24 28 5 rdna-fmul, 31 24 41 rdna-fadd, 32 31 sat,
    31 26 25 rdna-fmul, 33 27 43 rdna-fmul, 31 31 33 rdna-fsub,
    31 31 25 rdna-fmul, 28 31 13 rdna-fadd,
    25 28 5 rdna-fmul, 31 25 41 rdna-fadd, 33 31 sat,
    29 14 40 rdna-flt, 30 16 40 rdna-flt, 31 18 40 rdna-flt,
    36 42 29 rdna-fsub, 34 36 30 rdna-fmul,
    36 42 30 rdna-fsub, 37 36 31 rdna-fmul, 34 34 37 rdna-fadd,
    36 42 31 rdna-fsub, 35 29 36 rdna-fmul,
    37 42 29 rdna-fsub, 37 37 30 rdna-fmul, 37 37 36 rdna-fmul, 35 35 37 rdna-fadd,
    37 42 30 rdna-fsub, 37 29 37 rdna-fmul, 37 37 31 rdna-fmul, 35 35 37 rdna-fadd,
    36 34 32 rdna-fmul, 37 35 33 rdna-fmul, 36 36 37 rdna-fsub,
    36 36 39 rdna-fmul, 10 10 36 rdna-fadd,
    48 24 34 wterm, 48 25 35 wterm, ;

\ Vertical ray. Signed coverage lands in v11 and the weight in v49.

: vert, ( -- )
    31 15 43 rdna-fmul, 20 13 31 rdna-fsub, 20 20 17 rdna-fadd,
    21 13 15 rdna-fsub,
    31 21 21 rdna-fmul, 33 20 13 rdna-fmul, 31 31 33 rdna-fsub,
    31 31 40 fmax, 22 31 rdna-sqrt,
    31 20 20 rdna-fmul, 31 31 44 rdna-fadd, 23 20 31 33 rdna-fdiv,
    31 21 22 rdna-fsub, 24 31 23 rdna-fmul,
    31 21 22 rdna-fadd, 25 31 23 rdna-fmul,
    31 16 43 rdna-fmul, 26 14 31 rdna-fsub, 26 26 18 rdna-fadd,
    27 14 16 rdna-fsub,
    31 26 24 rdna-fmul, 33 27 43 rdna-fmul, 31 31 33 rdna-fsub,
    31 31 24 rdna-fmul, 28 31 14 rdna-fadd,
    24 28 5 rdna-fmul, 31 24 41 rdna-fadd, 32 31 sat,
    31 26 25 rdna-fmul, 33 27 43 rdna-fmul, 31 31 33 rdna-fsub,
    31 31 25 rdna-fmul, 28 31 14 rdna-fadd,
    25 28 5 rdna-fmul, 31 25 41 rdna-fadd, 33 31 sat,
    29 13 40 rdna-flt, 30 15 40 rdna-flt, 31 17 40 rdna-flt,
    36 42 29 rdna-fsub, 34 36 30 rdna-fmul,
    36 42 30 rdna-fsub, 37 36 31 rdna-fmul, 34 34 37 rdna-fadd,
    36 42 31 rdna-fsub, 35 29 36 rdna-fmul,
    37 42 29 rdna-fsub, 37 37 30 rdna-fmul, 37 37 36 rdna-fmul, 35 35 37 rdna-fadd,
    37 42 30 rdna-fsub, 37 29 37 rdna-fmul, 37 37 31 rdna-fmul, 35 35 37 rdna-fadd,
    36 35 33 rdna-fmul, 37 34 32 rdna-fmul, 36 36 37 rdna-fsub,
    36 36 39 rdna-fmul, 11 11 36 rdna-fadd,
    49 24 34 wterm, 49 25 35 wterm, ;

\ Weighted nonzero-fill coverage, left in v22. v53 is the linear epsilon.

: coverage, ( -- )
    20 10 48 rdna-fmul, 21 11 49 rdna-fmul, 20 20 21 rdna-fadd, 20 20 rdna-fabs,
    21 48 49 rdna-fadd, 21 21 53 fmax, 22 20 21 33 rdna-fdiv,
    20 10 rdna-fabs, 21 11 rdna-fabs, 20 20 21 fmin,
    22 22 20 fmax, 22 22 sat, ;

\ Store grayscale coverage and opaque alpha at the output offset in v2.

: calc-coverage, ( -- )
    coverage,
    2 22 4 0 global-store-b32, 2 22 4 4 global-store-b32, 2 22 4 8 global-store-b32,
    2 42 4 12 global-store-b32, ;

\ Kernel that loops over every curve. Kernarg is 128 bytes:
\ output u64, curves u64, count u32, regx0, regy0b, emPerPix, ppe.

: build-kernel ( -- elf-addr elf-size )
    flow-reset reset-code
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b32,
    10 0 24 s-load-b32, 11 0 28 s-load-b32, 12 0 32 s-load-b32, 13 0 36 s-load-b32,
    wait-scalar,
    50 10 v-mov, 51 11 v-mov, 52 12 v-mov, 5 13 v-mov,
    40 0 v-literal, 41 $3f000000 v-literal, 42 $3f800000 v-literal,
    43 $40000000 v-literal, 44 2.3283064e-10 fbits v-literal,
    39 $3f800000 v-literal,
    53 $37800000 v-literal,
    16 2 133 s-shl, 1 16 0 37 vop2,
    2 132 1 24 vop2,
    6 255 v-literal, 3 257 6 27 vop2, 4 136 1 25 vop2,
    3 3 v-cvt-f32-u32, 4 4 v-cvt-f32-u32,
    3 259 41 3 vop2, 4 260 41 3 vop2,
    3 3 52 rdna-fmul, 3 3 50 rdna-fadd,
    4 4 52 rdna-fmul, 4 51 4 rdna-fsub,
    10 128 v-mov, 11 128 v-mov, 12 128 v-mov,
    48 128 v-mov, 49 128 v-mov,
    flow-label flow-label {: done top :}
    top flow-mark
    8 128 s-cmp-eq, done flow-scc1,
    13 12 6 0 global-load-b32, 14 12 6 4 global-load-b32,
    15 12 6 8 global-load-b32, 16 12 6 12 global-load-b32,
    17 12 6 16 global-load-b32, 18 12 6 20 global-load-b32, wait-loads,
    13 13 3 rdna-fsub, 14 14 4 rdna-fsub, 15 15 3 rdna-fsub,
    16 16 4 rdna-fsub, 17 17 3 rdna-fsub, 18 18 4 rdna-fsub,
    horiz, vert,
    12 152 12 37 vop2,
    8 8 129 s-sub,
    top flow-jump,
    done flow-mark
    calc-coverage,
    wait-stores, endpgm, flow-resolve
    elf-defaults 64 elf-vgprs ! false elf-workgroup-y !
    code@ 128 make-code-object ;

\ One band loop. The counter SGPR counts down from s8. v39 is i < count.
\ Save EXEC in s30 so exhausted lanes never gather outside their band lists.

: band-loop, ( counter-sgpr count-vgpr start-vgpr ray-xt -- )
    flow-label flow-label {: ctr cnt start ray done top :}
    ctr 8 s-mov, 12 128 v-mov,
    top flow-mark
    ctr 128 s-cmp-eq, done flow-scc1,
    cnt 256 + 12 76 vopc, 39 rdna-bool,
    30 wave-mask,
    38 130 12 24 vop2, 38 start 256 + 38 37 vop2,
    62 38 10 0 global-load-b32, wait-loads,
    13 62 6 0 global-load-b32, 14 62 6 4 global-load-b32,
    15 62 6 8 global-load-b32, 16 62 6 12 global-load-b32,
    17 62 6 16 global-load-b32, 18 62 6 20 global-load-b32, wait-loads,
    13 13 3 rdna-fsub, 14 14 4 rdna-fsub, 15 15 3 rdna-fsub,
    16 16 4 rdna-fsub, 17 17 3 rdna-fsub, 18 18 4 rdna-fsub,
    ray execute
    30 wave-restore,
    12 129 12 37 vop2, ctr ctr 129 s-sub,
    top flow-jump, done flow-mark ;

\ Banded kernel. Band headers are 16 pairs of count and list offset.
\ Kernarg adds the band pointer, the band transform, and the max trip count.

: build-banded-kernel ( -- elf-addr elf-size )
    flow-reset reset-code
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 10 0 16 s-load-b64,
    8 0 56 s-load-b32,
    20 0 24 s-load-b32, 21 0 28 s-load-b32, 22 0 32 s-load-b32, 23 0 36 s-load-b32,
    24 0 40 s-load-b32, 25 0 44 s-load-b32, 26 0 48 s-load-b32, 27 0 52 s-load-b32,
    wait-scalar,
    50 20 v-mov, 51 21 v-mov, 52 22 v-mov, 5 23 v-mov,
    54 24 v-mov, 55 25 v-mov, 56 26 v-mov, 57 27 v-mov,
    40 0 v-literal, 41 $3f000000 v-literal, 42 $3f800000 v-literal, 43 $40000000 v-literal,
    44 2.3283064e-10 fbits v-literal,
    45 $40e00000 v-literal, 46 $41000000 v-literal, 47 $42800000 v-literal,
    53 $37800000 v-literal,
    16 2 133 s-shl, 1 16 0 37 vop2, 2 132 1 24 vop2,
    6 255 v-literal, 3 257 6 27 vop2, 4 136 1 25 vop2,
    3 3 v-cvt-f32-u32, 4 4 v-cvt-f32-u32,
    3 259 41 3 vop2, 4 260 41 3 vop2,
    3 3 52 rdna-fmul, 3 3 50 rdna-fadd,
    4 4 52 rdna-fmul, 4 51 4 rdna-fsub,
    20 4 55 rdna-fmul, 20 20 57 rdna-fadd, 20 20 rdna-floor,
    20 20 40 fmax, 20 20 45 fmin, 20 20 46 rdna-fmul, 21 20 v-cvt-u32-f32,
    58 21 10 0 global-load-b32, 59 21 10 4 global-load-b32,
    22 3 54 rdna-fmul, 22 22 56 rdna-fadd, 22 22 rdna-floor,
    22 22 40 fmax, 22 22 45 fmin, 22 22 46 rdna-fmul, 22 22 47 rdna-fadd, 23 22 v-cvt-u32-f32,
    60 23 10 0 global-load-b32, 61 23 10 4 global-load-b32, wait-loads,
    10 128 v-mov, 11 128 v-mov, 48 128 v-mov, 49 128 v-mov,
    14 58 59 ['] horiz, band-loop,
    15 60 61 ['] vert, band-loop,
    calc-coverage,
    wait-stores, endpgm, flow-resolve
    elf-defaults 64 elf-vgprs ! false elf-workgroup-y !
    code@ 128 make-code-object ;

\ Character grid. Cells are 32 pixels. Glyph descriptors select a band base
\ and a band transform in the shared buffers. Output is coverage times color.

: build-grid-kernel ( -- elf-addr elf-size )
    flow-reset reset-code
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 10 0 16 s-load-b64,
    12 0 24 s-load-b64, 18 0 32 s-load-b64, 20 0 48 s-load-b64,
    14 0 40 s-load-b32, 8 0 44 s-load-b32, wait-scalar,
    5 14 v-mov,
    40 0 v-literal, 41 $3f000000 v-literal, 42 $3f800000 v-literal, 43 $40000000 v-literal,
    44 2.3283064e-10 fbits v-literal,
    45 $40e00000 v-literal, 46 $41000000 v-literal, 47 $42800000 v-literal, 53 $37800000 v-literal,
    16 2 133 s-shl, 1 16 0 37 vop2, 2 132 1 24 vop2,
    6 255 v-literal, 3 257 6 27 vop2, 4 136 1 25 vop2,
    6 133 3 25 vop2, 7 133 4 25 vop2,
    8 131 7 24 vop2, 8 262 8 37 vop2, 8 130 8 24 vop2,
    9 8 12 0 global-load-b32, wait-loads,
    10 133 9 24 vop2,
    50 10 18 0 global-load-b32, 54 10 18 4 global-load-b32, 55 10 18 8 global-load-b32,
    56 10 18 12 global-load-b32, 57 10 18 16 global-load-b32, wait-loads,
    6 31 v-literal, 3 259 6 27 vop2, 4 260 6 27 vop2,
    3 3 v-cvt-f32-u32, 4 4 v-cvt-f32-u32, 3 259 41 3 vop2, 4 260 41 3 vop2,
    6 $3d000000 v-literal, 3 259 6 8 vop2,
    4 260 6 8 vop2, 4 42 4 rdna-fsub,
    20 4 55 rdna-fmul, 20 20 57 rdna-fadd, 20 20 rdna-floor, 20 20 40 fmax, 20 20 45 fmin,
    20 20 46 rdna-fmul, 21 20 v-cvt-u32-f32, 21 306 21 37 vop2,
    58 21 10 0 global-load-b32, 59 21 10 4 global-load-b32,
    22 3 54 rdna-fmul, 22 22 56 rdna-fadd, 22 22 rdna-floor, 22 22 40 fmax, 22 22 45 fmin,
    22 22 46 rdna-fmul, 22 22 47 rdna-fadd, 23 22 v-cvt-u32-f32, 23 306 23 37 vop2,
    60 23 10 0 global-load-b32, 61 23 10 4 global-load-b32, wait-loads,
    10 128 v-mov, 11 128 v-mov, 48 128 v-mov, 49 128 v-mov,
    14 58 59 ['] horiz, band-loop,
    15 60 61 ['] vert, band-loop,
    coverage,
    30 130 8 24 vop2,
    31 30 20 0 global-load-b32, 32 30 20 4 global-load-b32, 33 30 20 8 global-load-b32, wait-loads,
    31 31 22 rdna-fmul, 32 32 22 rdna-fmul, 33 33 22 rdna-fmul,
    2 31 4 0 global-store-b32, 2 32 4 4 global-store-b32, 2 33 4 8 global-store-b32,
    2 42 4 12 global-store-b32,
    wait-stores, endpgm, flow-resolve
    elf-defaults 64 elf-vgprs ! false elf-workgroup-y !
    code@ 128 make-code-object ;

\ Inverse-perspective crawl. Screen position becomes a cell in the text plane.
\ Coverage is multiplied by an in-bounds mask.

: build-crawl-kernel ( -- elf-addr elf-size )
    flow-reset reset-code
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 10 0 16 s-load-b64,
    12 0 24 s-load-b64, 18 0 32 s-load-b64, 8 0 40 s-load-b32,
    20 0 44 s-load-b32, 21 0 48 s-load-b32, 22 0 52 s-load-b32, 23 0 56 s-load-b32,
    24 0 60 s-load-b32, 25 0 64 s-load-b32, 26 0 68 s-load-b32, 27 0 72 s-load-b32,
    wait-scalar,
    70 20 v-mov, 71 21 v-mov, 72 22 v-mov, 73 23 v-mov,
    74 24 v-mov, 75 25 v-mov, 76 26 v-mov, 77 27 v-mov,
    40 0 v-literal, 41 $3f000000 v-literal, 42 $3f800000 v-literal, 43 $40000000 v-literal,
    44 2.3283064e-10 fbits v-literal,
    45 $40e00000 v-literal, 46 $41000000 v-literal, 47 $42800000 v-literal, 53 $37800000 v-literal,
    78 $3a83126f v-literal,
    16 2 133 s-shl, 1 16 0 37 vop2, 2 132 1 24 vop2,
    6 255 v-literal, 3 257 6 27 vop2, 4 136 1 25 vop2,
    3 3 v-cvt-f32-u32, 4 4 v-cvt-f32-u32, 3 259 41 3 vop2, 4 260 41 3 vop2,
    6 $3c000000 v-literal, 3 259 6 8 vop2, 4 260 6 8 vop2,
    3 3 42 rdna-fsub, 4 42 4 rdna-fsub,
    20 71 4 rdna-fsub,
    21 20 78 fmax, 22 72 21 33 rdna-fdiv,
    23 3 22 rdna-fmul, 23 23 73 rdna-fmul, 24 76 41 rdna-fmul, 23 23 24 rdna-fadd,
    25 22 74 rdna-fmul, 25 25 70 rdna-fadd,
    26 23 rdna-floor, 27 25 rdna-floor,
    63 20 78 rdna-fgt,
    29 23 40 rdna-fge, 63 63 29 rdna-fmul, 29 23 76 rdna-flt, 63 63 29 rdna-fmul,
    29 25 40 rdna-fge, 63 63 29 rdna-fmul, 29 25 77 rdna-flt, 63 63 29 rdna-fmul,
    30 26 40 fmax, 31 76 42 rdna-fsub, 30 30 31 fmin,
    32 27 40 fmax, 33 77 42 rdna-fsub, 32 32 33 fmin,
    34 32 76 rdna-fmul, 34 34 30 rdna-fadd, 35 34 v-cvt-u32-f32, 35 130 35 24 vop2,
    9 35 12 0 global-load-b32, wait-loads,
    10 133 9 24 vop2,
    50 10 18 0 global-load-b32, 54 10 18 4 global-load-b32, 55 10 18 8 global-load-b32,
    56 10 18 12 global-load-b32, 57 10 18 16 global-load-b32, wait-loads,
    3 23 26 rdna-fsub,
    4 25 27 rdna-fsub,
    5 75 22 33 rdna-fdiv,
    20 4 55 rdna-fmul, 20 20 57 rdna-fadd, 20 20 rdna-floor, 20 20 40 fmax, 20 20 45 fmin,
    20 20 46 rdna-fmul, 21 20 v-cvt-u32-f32, 21 306 21 37 vop2,
    58 21 10 0 global-load-b32, 59 21 10 4 global-load-b32,
    22 3 54 rdna-fmul, 22 22 56 rdna-fadd, 22 22 rdna-floor, 22 22 40 fmax, 22 22 45 fmin,
    22 22 46 rdna-fmul, 22 22 47 rdna-fadd, 23 22 v-cvt-u32-f32, 23 306 23 37 vop2,
    60 23 10 0 global-load-b32, 61 23 10 4 global-load-b32, wait-loads,
    10 128 v-mov, 11 128 v-mov, 48 128 v-mov, 49 128 v-mov,
    14 58 59 ['] horiz, band-loop,
    15 60 61 ['] vert, band-loop,
    coverage, 22 22 63 rdna-fmul,
    2 22 4 0 global-store-b32, 2 22 4 4 global-store-b32, 2 22 4 8 global-store-b32,
    2 42 4 12 global-store-b32,
    wait-stores, endpgm, flow-resolve
    elf-defaults 80 elf-vgprs ! false elf-workgroup-y !
    code@ 128 make-code-object ;

\ Multiply a haiku color by coverage. The haiku buffer is bottom-origin, so
\ the color address is (gid xor 0xFF00) times the haiku stride.

: build-composite-kernel ( -- elf-addr elf-size )
    flow-reset reset-code
    4 0 0 s-load-b64, 6 0 8 s-load-b64, 8 0 16 s-load-b64, 10 0 24 s-load-b32, wait-scalar,
    11 10 v-mov,
    16 2 133 s-shl, 1 16 0 37 vop2, 2 132 1 24 vop2,
    3 2 6 0 global-load-b32, wait-loads,
    5 255 1 29 vop2, $0000ff00 d,
    5 261 267 v-mul-lo,
    6 5 8 0 global-load-b32, 7 5 8 4 global-load-b32, 9 5 8 8 global-load-b32, wait-loads,
    6 6 3 rdna-fmul, 7 7 3 rdna-fmul, 9 9 3 rdna-fmul,
    10 $3f800000 v-literal,
    2 6 4 0 global-store-b32, 2 7 4 4 global-store-b32, 2 9 4 8 global-store-b32,
    2 10 4 12 global-store-b32,
    wait-stores, endpgm, flow-resolve
    elf-defaults 16 elf-vgprs ! false elf-workgroup-y !
    code@ 128 make-code-object ;

