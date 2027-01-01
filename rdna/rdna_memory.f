\ Firth port of rdna35/rdna_memory.f.
\ Typed gfx1151 GLOBAL loads and conversions. No tensor/host policy.
\ Load rdna_asm.f first. Offsets are bytes; plain even SGPR base pairs only.
\ rdna-memory helper: typed load,.
: rdna-memory/typed-load,
    {: | l-target l-address l-base l-offset l-opcode :}
    ( dst offset-vgpr base-sgpr immediate opcode -- )
    to l-opcode to l-offset to l-base to l-address to l-target
    l-base 0 105 within l-base 1 and 0= and 0= s" invalid typed load base" ?err
    l-offset -4096 4096 within 0= s" typed GLOBAL offset out of range" ?err
    $dc020000 l-opcode 18 lshift or l-offset $1fff and or d,
    l-address vgpr? l-base 16 lshift or l-target vgpr? 24 lshift or d, ;

\ rdna-memory helper: global load u8,.
: global-load-u8,
    ( dst offset base immediate -- ) 16 rdna-memory/typed-load, ;

\ rdna-memory helper: global load i8,.
: global-load-i8,
    ( dst offset base immediate -- ) 17 rdna-memory/typed-load, ;

\ rdna-memory helper: global load u16,.
: global-load-u16,
    ( dst offset base immediate -- ) 18 rdna-memory/typed-load, ;

\ rdna-memory helper: global load i16,.
: global-load-i16,
    ( dst offset base immediate -- ) 19 rdna-memory/typed-load, ;

\ e32's source bit 7 selects the high half, not v128..255 on gfx11.
\ This API converts the low half of v0..127; destination remains v0..255.
\ rdna-memory helper: cvt f32 f16,.
: cvt-f32-f16,
    ( dst source-vgpr -- )
    dup 0 128 within 0= s" F16 low-half source must be v0..127" ?err
    256 + 11 vop1, ;

\ rdna-memory helper: cvt f32 i32,.
: cvt-f32-i32,
    ( dst source-vgpr -- ) vgpr? 256 + 5 vop1, ;

\ rdna-memory helper: cvt f32 u32,.
: cvt-f32-u32,
    ( dst source-vgpr -- ) vgpr? 256 + 6 vop1, ;

\ BF16 expansion is exact bit placement, preserving signed zero/NaN payload.
\ rdna-memory helper: cvt f32 bf16,.
: cvt-f32-bf16,
    ( dst source-vgpr -- ) 144 swap 24 vop2, ;

\ rdna-memory helper: rsqrt f32,.
: rsqrt-f32,
    ( dst source-vgpr -- ) vgpr? 256 + 46 vop1, ;

