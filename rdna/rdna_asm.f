\ Reusable gfx1151 instruction emitter. No language, stack model or runtime.
package rdna-asm
public
65536 constant code-capacity
create code-buffer code-capacity allot
variable code-size
variable generated-code-count
: code-generation-count generated-code-count @ ;
: reset-code 1 generated-code-count +! 0 code-size ! ;
: b, code-size @ code-capacity >= s" code buffer full" ?err
   code-buffer code-size @ + c! 1 code-size +! ;
: d, ( u32 -- ) 4 0 do dup $ff and b, 8 rshift loop drop ;
: code@ code-buffer code-size @ ;
: vgpr? dup 0 256 within 0= s" invalid VGPR" ?err ;
: src? dup 0 512 within 0= s" invalid source" ?err ;
: vop1, ( dst src op -- )
   dup 0 256 within 0= s" invalid VOP1 opcode" ?err
   >r src? swap vgpr? 17 lshift or r> 9 lshift or $7e000000 or d, ;
: vop2, ( dst src0 vsrc1 op -- )
   dup 0 64 within 0= s" invalid VOP2 opcode" ?err
   >r vgpr? 9 lshift swap src? or swap vgpr? 17 lshift or
   r> 25 lshift or d, ;
: v-mov, ( dst src -- ) 1 vop1, ;
: v-literal, ( dst bits -- ) swap 255 v-mov, d, ;
: wait-scalar, $bf89fc07 d, ;
: wait-stores, $bc7c0000 d, ;
: endpgm, $bfb00000 d, ;

\ SMEM pair load with NULL scalar offset. Plain even-numbered SGPR pairs only.
: s-load-b64, ( dst-sgpr base-sgpr byte-offset -- )
   {: target base offset :}
   target 0 105 within target 1 and 0= and 0= s" invalid load destination pair" ?err
   base 0 105 within base 1 and 0= and 0= s" invalid load base pair" ?err
   offset -1048576 1048576 within 0= s" SMEM offset out of range" ?err
   $f4040000 target 6 lshift or base 2/ or d,
   $f8000000 offset $1fffff and or d, ;

\ GLOBAL_STORE_B32 with scalar base pair and one VGPR byte offset. No cache flags.
: global-store-b32, ( offset-vgpr data-vgpr base-sgpr byte-offset -- )
   {: address data base offset :}
   base 0 105 within base 1 and 0= and 0= s" invalid store base pair" ?err
   offset -4096 4096 within 0= s" GLOBAL offset out of range" ?err
   $dc6a0000 offset $1fff and or d,
   address vgpr? data vgpr? 8 lshift or base 16 lshift or d, ;

\ VOPC writes VCC_LO for wave32; it does not change EXEC.
: vopc, ( src0 vsrc1 opcode -- )
   dup 0 256 within 0= s" invalid VOPC opcode" ?err
   >r vgpr? 9 lshift swap src? or r> 17 lshift or $7c000000 or d, ;

\ Register-only FMA, optionally negating src0. No literal/abs/clamp modifiers.
: v-fma, ( dst a b c negate-a -- )
   {: target a b c negative :}
   target vgpr? $d6130000 or d,
   a vgpr? 256 + b vgpr? 256 + 9 lshift or
   c vgpr? 256 + 18 lshift or negative 0<> if $20000000 or then d, ;

\ GLOBAL_LOAD_B32 uses the same scalar-base/byte-address form as stores.
: global-load-b32, ( dst offset-vgpr base-sgpr byte-offset -- )
   {: target address base offset :}
   base 0 105 within base 1 and 0= and 0= s" invalid load base pair" ?err
   offset -4096 4096 within 0= s" GLOBAL offset out of range" ?err
   $dc520000 offset $1fff and or d,
   address vgpr? base 16 lshift or target vgpr? 24 lshift or d, ;
\ Single uniform load into a plain SGPR. Used for extended shader arguments.
: s-load-b32, ( dst-sgpr base-sgpr byte-offset -- )
   {: target base offset :}
   target 0 106 within 0= s" invalid scalar destination" ?err
   base 0 105 within base 1 and 0= and 0= s" invalid scalar base pair" ?err
   offset -1048576 1048576 within 0= s" SMEM offset out of range" ?err
   $f4000000 target 6 lshift or base 2/ or d,
   $f8000000 offset $1fffff and or d, ;
: wait-loads, $bf8903f7 d, ;
\ One-off wave32 write predicate: caller reserves s6 and restores EXEC after store.
: save-write-exec, $be86206a d, ;
: restore-write-exec, $befe0006 d, ;
\ Append an already emitted fragment, checking the single instruction buffer.
: append-code ( a u -- )
   dup code-size @ + code-capacity > s" code buffer full" ?err
   dup >r code-buffer code-size @ + swap move r> code-size +! ;
end-package

