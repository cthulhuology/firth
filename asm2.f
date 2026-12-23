\ asm2.f
\
\ Later-stage assembler extensions, loaded AFTER base asm.f.  These are not needed
\ to bootstrap the target core (const/core/alu) or to assemble the base kernel --
\ they exist for the C FFI (ffi.f): sized/extending integer moves and the SSE
\ scalar-float path.  Base asm.f stays lean so SwiftForth can run it to compile the
\ target core, which then recompiles asm.f in the target environment.
\
\ Depends on base asm.f internals: alu2n, .r!/.b!/.w!, rex,, mod11, modr/m,
\ rr?/mem?, .r?/.b?, and the op1/op2 emit values.

: movw, ( dst src -- ) $66 ,c $8b $89 alu2n ;	\ 16-bit mov (operand-size prefix before REX)

\ load-form sized moves: dst is always the register (reg field), src the r/m.
\ (alu2's store convention gives the wrong operand roles for these, so direct.)
: movsxd, ( dst src -- )			\ dst(r64) <- sign-extend src(r/m32) ; REX.W 63 /r
	over 8 & if .r! then  dup 8 & if .b! then
	.w! rex, $63 ,c
	dup $80 & ~ if mod11 then  swap modr/m ;
: movzxw, ( dst src -- )			\ dst(r64) <- zero-extend src(r/m16) ; REX.W 0F B7 /r
	over 8 & if .r! then  dup 8 & if .b! then
	.w! rex, $0f ,c $b7 ,c
	dup $80 & ~ if mod11 then  swap modr/m ;
\ --- SSE / xmm (scalar) : the C FFI float path (x87 <-> memory <-> xmm) ---
\ only xmm0-7 matter (the ABI's float arg/result registers).  movsd/movss move
\ between an xmm reg and an xmm/memory operand; x87 values are staged through
\ memory (fstp-d/-s then movsd/movss), so no direct fpu<->xmm move is needed.
: xmm0 0 ;  : xmm1 1 ;  : xmm2 2 ;  : xmm3 3 ;
: xmm4 4 ;  : xmm5 5 ;  : xmm6 6 ;  : xmm7 7 ;
: ?rex, ( - ) rex if rex, then ;	\ emit REX only when a bit is set (xmm0-7 need none)
\ mandatory-prefix two-byte-opcode form, modeled on alu2 but: prefix before REX,
\ conditional REX (no forced .w!), 0F escape.  op1 = load (xmm<-r/m), op2 = store.
: sse, ( dst src prefix op1 op2 -- )
	to op2 to op1 ,c		\ emit the mandatory prefix first (before REX)
	dup $80 & over $80 & or if .b? .r? else
		dup 8 & if .r! then over 8 & if .b! then then
	?rex, $0f ,c
	rr? if mod11 then
	mem? if swap op1 else op2 then ,c
	modr/m ;
: movsd, ( dst src -- ) $f2 $10 $11 sse, ;	\ scalar double  (F2 0F 10/11)
: movss, ( dst src -- ) $f3 $10 $11 sse, ;	\ scalar single  (F3 0F 10/11)
