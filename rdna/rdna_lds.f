\ Firth port of rdna35/rdna_lds.f.
\ gfx1151 workgroup-local memory and synchronization primitives.
\ Load rdna_asm.f first. The caller declares lds-bytes in its ELF descriptor.
\ lds limit.
65536 constant rdna-lds/lds-limit

\ Storage for lds cursor.
variable rdna-lds/lds-cursor

\ Discard process-local runtime state in saved images.
rdna-lds/lds-cursor cell volatile

\ rdna-lds helper: offset?.
: rdna-lds/offset?
    ( bytes -- bytes )
    dup 0 65536 within 0= s" LDS immediate offset exceeds u16" ?err ;

\ Compilation-local bump allocation. Alignment is a positive power of two.
\ Reset once per kernel; allocations are relative to each workgroup's LDS base.
\ rdna-lds helper: lds reset.
: lds-reset
    ( -- ) 0 rdna-lds/lds-cursor ! ;

\ rdna-lds helper: lds bytes.
: lds-bytes
    ( -- bytes ) rdna-lds/lds-cursor @ ;

\ rdna-lds helper: lds allocate.
: lds-allocate
    {: | l-bytes l-alignment :}
    ( bytes alignment -- byte-offset )
    to l-alignment to l-bytes
    l-alignment 0> l-alignment rdna-lds/lds-limit <= and 0= s" invalid LDS alignment" ?err
    l-alignment l-alignment 1- and s" LDS alignment must be power of two" ?err
    l-bytes 0> l-bytes rdna-lds/lds-limit <= and 0= s" invalid LDS allocation size" ?err
    rdna-lds/lds-cursor @ l-alignment 1- + l-alignment negate and
    dup l-bytes + rdna-lds/lds-limit > s" workgroup LDS exceeds 64 KiB" ?err
    dup l-bytes + rdna-lds/lds-cursor ! ;

\ Byte-addressed per-lane LDS store/load. The immediate offset is unsigned u16;
\ no GDS/relative addressing flags are exposed. DWORD addresses must be aligned
\ and within the declared allocation; dynamic VGPR addresses are caller-owned.
\ rdna-lds helper: ds store b32,.
: ds-store-b32,
    {: | l-address l-data l-offset :}
    ( address-vgpr data-vgpr byte-offset -- )
    to l-offset to l-data to l-address
    l-address vgpr? drop l-data vgpr? drop l-offset rdna-lds/offset? $d8340000 or d,
    l-address l-data 8 lshift or d, ;

\ rdna-lds helper: ds load b32,.
: ds-load-b32,
    {: | l-target l-address l-offset :}
    ( dst-vgpr address-vgpr byte-offset -- )
    to l-offset to l-address to l-target
    l-target vgpr? drop l-address vgpr? drop l-offset rdna-lds/offset? $d8d80000 or d,
    l-address l-target 24 lshift or d, ;

\ S_BARRIER synchronizes waves, but does NOT wait for outstanding memory.
\ Every live wave must reach barriers in the same order, outside lane masks.
\ rdna-lds helper: s barrier,.
: s-barrier,
    ( -- ) $bfbd0000 d, ;

\ Complete prior LDS reads/writes in this wave, then rendezvous the workgroup.
\ Use after producers write a tile and again before overwriting a consumed tile.
\ This does not wait for GLOBAL traffic: wait-loads,/wait-stores, remain separate.
\ rdna-lds helper: lds barrier,.
: lds-barrier,
    ( -- ) wait-scalar, s-barrier, ;

