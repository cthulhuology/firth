\ Wave32 scalar and integer helpers for gfx1151. Load rdna_asm.f first.
\ Arithmetic and compares clobber SCC. MOV does not. Multiply preserves
\ SCC and EXEC. Unsigned vector compares clobber VCC_LO only.

\ Reject a plain SGPR outside 0..105.

: sgpr? ( n -- n )
    dup 0 106 within 0= s" invalid plain SGPR" ?err ;

\ Accept an SGPR or a literal encoding in 128..208.

: scalar-source? ( n -- n )
    dup 0 106 within over 128 209 within or 0= s" invalid scalar source" ?err ;

\ SOP2 with a register destination and two scalar sources.

: sop2, ( dst src0 src1 opcode -- )
    {: target a b opcode :}
    target sgpr? 16 lshift a scalar-source? or
    b scalar-source? 8 lshift or opcode 23 lshift or $80000000 or d, ;

\ Copy a scalar source into an SGPR.

: s-mov, ( dst src -- )
    scalar-source? swap sgpr? 16 lshift or $be800000 or d, ;

\ Move a 32-bit literal into an SGPR.

: s-literal, ( dst bits -- )
    swap sgpr? 16 lshift $be8000ff or d, d, ;

\ Add two scalar sources.

: s-add, ( dst a b -- )
    0 sop2, ;

\ Subtract src1 from src0.

: s-sub, ( dst a b -- )
    1 sop2, ;

\ Shift src0 left by src1.

: s-shl, ( dst a b -- )
    8 sop2, ;

\ Set SCC when the two scalar sources are equal.

: s-cmp-eq, ( a b -- )
    scalar-source? 8 lshift swap scalar-source? or $bf060000 or d, ;

\ Set SCC when src0 is signed-less than src1.

: s-cmp-lt, ( a b -- )
    scalar-source? 8 lshift swap scalar-source? or $bf0a0000 or d, ;

\ Intersect EXEC with VCC_LO and keep the previous EXEC in an SGPR.
\ SCC is clobbered. Restore with wave-restore,.

: wave-mask, ( save-sgpr -- )
    sgpr? 16 lshift $be80206a or d, ;

\ Restore EXEC saved by wave-mask,.

: wave-restore, ( save-sgpr -- )
    sgpr? $befe0000 or d, ;

\ Low 32 bits of a vector multiply. Sources are registers, not literals.

: v-mul-lo, ( dst src0 src1 -- )
    {: target a b :}
    a 255 = b 255 = or s" multiply literal requires a register" ?err
    target vgpr? $d72c0000 or d, a src? b src? 9 lshift or d, ;

\ High 32 bits of a vector multiply. Sources are registers, not literals.

: v-mul-hi, ( dst src0 src1 -- )
    {: target a b :}
    a 255 = b 255 = or s" multiply literal requires a register" ?err
    target vgpr? $d72d0000 or d, a src? b src? 9 lshift or d, ;

\ Set VCC when the lane index is below a scalar bound.

: v-index-below, ( bound-sgpr index-vgpr -- )
    >r sgpr? r> 76 vopc, ;

