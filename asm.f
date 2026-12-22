\ asm.f
\ x86-64 assembler

: ~ not ;
: & and ;
: | or ;
: ^ xor ;
: >< within ;

0 value 'c
0 value 'code	

: ,c ( c -- ) 'c 'code + c! 'c 1 + to 'c ;

: imm8, ,c ;

: imm16, dup $ff & ,c 8 rshift ,c ;

: imm32, dup $ff & ,c
	8 rshift dup $ff & ,c
	8 rshift dup $ff & ,c
	8 rshift $ff & ,c ;

: imm32! ( n a -- ) L! ;

: imm64, imm32, imm32, ; 

: short? -80 80 within ;
: long? short? ~ ;

0 value rex
0 value modb
0 value sib
0 value disp
0 value imm8?
0 value imm32?
0 value imm64?

\ reset the
: nexti 0 to modb 0 to rex 0 to sib 0 to disp 0 to imm8? 0 to imm32? 0 to imm64? ;

: .w! rex 8 | to rex ;
: .b! rex 1 | to rex ;
: .r! rex 4 | to rex ;
: .b? dup 8 & if .b! then ;
\ REX.R extends the modrm reg field. A memory dest encodes the base in
\ r/m, and [r8]-[r15] already set REX.B, so bit 3 of a memory operand
\ must not also set REX.R. That bit is the base register, not the reg field.
: .r? over dup $80 & if drop else 8 & if .r! then then ;
: rex, $40 rex | ,c 0 to rex ; 	\ we're always wide for now

: r15 $f ;
: r14 $e ;
: r13 $d ;
: r12 $c ;
: r11 $b ;
: r10 $a ;
: r9  9  ;
: r8  8  ;
: rdi 7 ;
: rsi 6 ;
: rbp 5 ;
: rsp 4 ;
: rbx 3 ;
: rdx 2 ;
: rcx 1 ;
: rax 0 ;

: mod00 0   to modb ;
: mod01 $40 to modb ;
: mod10 $80 to modb ;
: mod11 $C0 to modb ;

: imm8 ( n -- ) mod01 1 to imm8? to disp ;
: imm32 ( n -- ) mod10 1 to imm32? to disp ;
: imm? ( offset - ) dup short? if imm8 else imm32 then ;

: mem $80 | ;
: mem? dup $80 & ;
: rr? over $80 & over $80 & | ~ ;

: .sib! $24 to sib ;
: sib? sib if sib ,c then 0 to sib ;

: [rax] ( offset -- rm ) imm? rax mem ;
: [rcx] ( offset -- rm ) imm? rcx mem ;
: [rdx] ( offset -- rm ) imm? rdx mem ;
: [rbx] ( offset -- rm ) imm? rbx mem ;
: [rbp] ( offset -- rm ) imm? rbp mem ;
: [rsp] ( offset -- rm ) imm? .sib! rsp mem ; 
: [rsi] ( offset -- rm ) imm? rsi mem ;
: [rdi] ( offset -- rm ) imm? rdi mem ;
: [r8]  ( offset -- rm ) imm? .b! r8 mem ;
: [r9]  ( offset -- rm ) imm? .b! r9 mem ; 
: [r10] ( offset -- rm ) imm? .b! r10 mem ; 
: [r11] ( offset -- rm ) imm? .b! r11 mem ; 
: [r12] ( offset -- rm ) imm? .sib! .b! r12 mem ;
: [r13] ( offset -- rm ) imm? .b! r13 mem ; 
: [r14] ( offset -- rm ) imm? .b! r14 mem ;
: [r15] ( offset -- rm ) imm? .b! r15 mem ;

: rm  7 & ;
: reg rm 3 lshift ;
: modr/m ( rm reg -- ) 
	reg swap rm | modb | ,c
	sib?
	imm8? if disp imm8, then
	imm32? if disp imm32, then 
	nexti ;

\ Register call.  The original left modb at 00, which encodes call [reg].
: call, ( reg -- )
	0 to rex dup 8 & if .b! rex, then
	$ff ,c mod11 2 modr/m ;

: jmp, ( reg -- )
	0 to rex dup 8 & if .b! rex, then
	$ff ,c mod11 4 modr/m ;

: #call, ( imm32 - ) $e8 imm32, ;
: #jmp,  ( imm32 - ) $e9 imm32, ;

: #js,  ( imm32 - ) $0f ,c $88 ,c imm32, ;
: #jns, ( imm32 - ) $0f ,c $89 ,c imm32, ;
: #je,  ( imm32 - ) $0f ,c $84 ,c imm32, ;	\ same opcode as #jz,
: #jz,  ( imm32 - ) $0f ,c $84 ,c imm32, ;
: #jne, ( imm32 - ) $0f ,c $85 ,c imm32, ;	\ same opcode as #jnz,
: #jnz, ( imm32 - ) $0f ,c $85 ,c imm32, ;
: #jge, ( imm32 - ) $0f ,c $8d ,c imm32, ;
: #jg,  ( imm32 - ) $0f ,c $8f ,c imm32, ;
: #jle, ( imm32 - ) $0f ,c $8e ,c imm32, ;
: #jl,  ( imm32 - ) $0f ,c $8c ,c imm32, ;
: #jb,  ( imm32 - ) $0f ,c $82 ,c imm32, ;	\ unsigned below (<)
: #jae, ( imm32 - ) $0f ,c $83 ,c imm32, ;	\ unsigned above-or-equal (>=)

0 value op1 
0 value op2
: alu2  ( dst src op1 op2 -- )
	to op2 to op1
	\ Register-register uses the op2 form, add r/m, reg. The reg field
	\ is src (REX.R) and r/m is dst (REX.B). Memory keeps the other
	\ assignment: [r8]-[r15] already set REX.B, and .b?/.r? match
	\ mov reg, r/m.
	dup $80 & over $80 & or if
		.b? .r?
	else
		dup 8 & if .r! then
		over 8 & if .b! then
	then
	.w! rex,
	rr? if mod11 then
	mem? if swap op1 else op2 then ,c
	modr/m ;

0 value op3
: #alu2 ( reg n op1 op2 op3 -- )
	to op3 to op2 to op1 >r .b? .w! rex, r>
	dup imm?
	short? if op1 else op2 then
	,c mod11 op3 modr/m ;

: alu1 ( reg f -- ) to op1 to op2 .b? .w! rex, op2 ,c mod11 op1 modr/m ;

: mov, ( dst src -- ) $8b $89 alu2 ;

\ One 64-bit immediate, and REX.B when the register is r8-r15.
: #mov, ( reg n -- )
	>r 0 to rex .b? .w! rex, rm $B8 + ,c
	r> 8 0 do dup $ff & ,c 8 rshift loop drop ;

: add,  ( dst src -- )   3   1 alu2 ;
: sub,  ( dst src -- ) $2b $29 alu2 ;
: and,  ( dst src -- ) $23 $21 alu2 ;
: or,   ( dst src -- ) $0b $09 alu2 ;
: xor,  ( dst src -- ) $33 $31 alu2 ;
: test, ( dst src -- ) $85 $85 alu2 ;
: cmp,  ( dst src -- ) $3b $39 alu2 ;
: xchg, ( dst src -- ) $87 $87 alu2 ;

: #add, ( reg n -- ) $83 $81 0 #alu2 ;
: #or,  ( reg n -- ) $83 $81 1 #alu2 ;
: #and, ( reg n -- ) $83 $81 4 #alu2 ;
: #sub, ( reg n -- ) $83 $81 5 #alu2 ;
: #xor, ( reg n -- ) $83 $81 6 #alu2 ;
: #sar, ( reg n -- ) $c1 $c1 7 #alu2 ;
: #sal, ( reg n -- ) $c1 $c1 4 #alu2 ;
: #shr, ( reg n -- ) $c1 $c1 5 #alu2 ;
: #shl, ( reg n -- ) $c1 $c1 4 #alu2 ;
: #cmp, ( reg n -- ) $83 $81 7 #alu2 ;
: lea, ( dst mem -- ) $8d $8d alu2 ;

\ No REX.W. Byte and dword forms used by c! and l!.
: alu2n ( dst src op1 op2 -- )
	to op2 to op1 .b? .r? rex,
	rr? if mod11 then
	mem? if swap op1 else op2 then ,c
	modr/m ;

: movb, ( dst src -- ) $8a $88 alu2n ;
: movl, ( dst src -- ) $8b $89 alu2n ;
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

: inc,  ( reg - ) $ff 0 alu1 ;
: dec,  ( reg - ) $ff 1 alu1 ;
: not,  ( reg - ) $f7 2 alu1 ;
: neg,  ( reg - ) $f7 3 alu1 ;
: shl,  ( reg - ) $d3 4 alu1 ;		\ shl reg, cl
: shr,  ( reg - ) $d3 5 alu1 ;		\ shr reg, cl
: mul,  ( reg - ) $f7 4 alu1 ;
: imul, ( reg - ) $f7 5 alu1 ;
: div,  ( reg - ) $f7 6 alu1 ;
: idiv, ( reg - ) $f7 7 alu1 ;

: push, ( reg -- )
	0 to rex dup 8 & if .b! rex, then rm $50 + ,c ;
: pop, ( reg -- )
	0 to rex dup 8 & if .b! rex, then rm $58 + ,c ;

: #test, ( n reg - ) .w! rex, $f7 ,c mod11 0 modr/m imm32, ;

: nop,     ( - ) $90 ,c ;
: ret,     ( - ) $c3 ,c ;
: syscall, ( - ) $0f ,c $05 ,c ;
: cqo,     ( - ) .w! rex, $99 ,c ;
: cmpsb,   ( - ) $a6 ,c ;		\ cmp byte [rsi],[rdi]; advance rsi,rdi
: movsb,   ( - ) $a4 ,c ;		\ copy byte [rsi]->[rdi]; advance rsi,rdi
: stosb,   ( - ) $aa ,c ;		\ store al at [rdi]; advance rdi
: repe,    ( - ) $f3 ,c ;		\ repeat prefix (rcx--); F3 = rep for stos / repe for cmps
: cld,     ( - ) $fc ,c ;		\ direction flag = forward

\ set al to 0/1 on a signed condition, and zero-extend al into rax; used to
\ build forth flags (-1 true / 0 false): cmp ... , set.. , movzxb, neg
: sete,   ( - ) $0f ,c $94 ,c $c0 ,c ;	\ al = (ZF)        : equal
: setne,  ( - ) $0f ,c $95 ,c $c0 ,c ;	\ al = (~ZF)       : not equal
: setb,   ( - ) $0f ,c $92 ,c $c0 ,c ;	\ al = (CF)        : unsigned <
: setl,   ( - ) $0f ,c $9c ,c $c0 ,c ;	\ al = (SF<>OF)    : signed <
: setle,  ( - ) $0f ,c $9e ,c $c0 ,c ;	\ al = (ZF|SF<>OF) : signed <=
: setg,   ( - ) $0f ,c $9f ,c $c0 ,c ;	\ al = signed >
: setge,  ( - ) $0f ,c $9d ,c $c0 ,c ;	\ al = signed >=
: movzxb, ( - ) $48 ,c $0f ,c $b6 ,c $c0 ,c ;	\ movzx rax, al
: org,    ( - ) $48 ,c $8d ,c $05 ,c  $f9ffffff imm32, ;	\ lea rbx,[rip-7]

\ --- x87 fpu (for fmath): values live on the FPU register stack ST(0)-ST(7) ---
\ fixed-opcode forms:
: faddp,  ( - ) $de ,c $c1 ,c ;	\ st(1) += st(0), pop
: fsubp,  ( - ) $de ,c $e9 ,c ;	\ st(1) -= st(0), pop   (st(1)-st(0))
: fmulp,  ( - ) $de ,c $c9 ,c ;	\ st(1) *= st(0), pop
: fdivp,  ( - ) $de ,c $f9 ,c ;	\ st(1) /= st(0), pop   (st(1)/st(0))
: fdivrp, ( - ) $de ,c $f1 ,c ;	\ st(1) = st(0)/st(1), pop
: faddst, ( - ) $d8 ,c $c0 ,c ;	\ fadd st(0), st(0)
: fsqrt,  ( - ) $d9 ,c $fa ,c ;
: fabs,   ( - ) $d9 ,c $e1 ,c ;
: fchs,   ( - ) $d9 ,c $e0 ,c ;
: fld1,   ( - ) $d9 ,c $e8 ,c ;
: fldz,   ( - ) $d9 ,c $ee ,c ;
: fldpi,  ( - ) $d9 ,c $eb ,c ;
: fldl2t, ( - ) $d9 ,c $e9 ,c ;
: fldl2e, ( - ) $d9 ,c $ea ,c ;
: fldlg2, ( - ) $d9 ,c $ec ,c ;
: fldln2, ( - ) $d9 ,c $ed ,c ;
\ ST(i)-indexed forms:
: fld-st,  ( i - ) $d9 ,c $c0 + ,c ;	\ fld st(i)
: fxch,    ( i - ) $d9 ,c $c8 + ,c ;	\ fxch st(i)
: fstp-st, ( i - ) $dd ,c $d8 + ,c ;	\ fstp st(i)
\ memory forms (reg field = /digit, r/m = the [reg] operand; no REX so rax/rbp):
: fmem,    ( mem digit op - ) ,c modr/m ;
: fld-d,   ( mem - ) 0 $dd fmem, ;	\ fld   qword [mem]
: fstp-d,  ( mem - ) 3 $dd fmem, ;	\ fstp  qword [mem]
: fld-s,   ( mem - ) 0 $d9 fmem, ;	\ fld   dword [mem]
: fstp-s,  ( mem - ) 3 $d9 fmem, ;	\ fstp  dword [mem]
: fild-d,  ( mem - ) 5 $df fmem, ;	\ fild  qword [mem]
: fistp-d, ( mem - ) 7 $df fmem, ;	\ fistp qword [mem]
: fxam,     ( - ) $d9 ,c $e5 ,c ;	\ examine ST(0) -> C3:C0
: ftst,     ( - ) $d9 ,c $e4 ,c ;	\ compare ST(0) with 0.0
: fcompp,   ( - ) $de ,c $d9 ,c ;	\ compare ST(0),ST(1), pop both
: fstsw-ax, ( - ) $df ,c $e0 ,c ;	\ fnstsw ax  (status word -> ax)
: frndint,  ( - ) $d9 ,c $fc ,c ;	\ round ST(0) to integer (current mode)
: fstcw,    ( mem - ) 7 $d9 fmem, ;	\ fnstcw word [mem]
: fldcw,    ( mem - ) 5 $d9 fmem, ;	\ fldcw  word [mem]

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

\ jump patching: internal forward references held on the return stack.  patch
\ and resolve are immediate, and each pops its OWN return address, touches the
\ ref, then pushes the return address back before ; -- so the ref lives on the
\ return stack between them (the same juggle the loop-index words and
\ if/else/then use).
\ patch compiles a forward jump with the sentinel displacement $cafebabe and
\ leaves 'c (the end of the jump = what the rel32 is relative to) on the return
\ stack.  resolve writes the forward displacement (here - that address) into the
\ jump's slot (address - 4).  nest LIFO.
\   usage:   patch   ... body ...   resolve
: patch   $e9 ,c $cafebabe imm32, r> 'c >r >r ; immediate
: resolve r> 'c r@ - 'code -4 + r> + imm32! >r ; immediate
: offset 'c ' - ; immediate

\ --- control flow (immediate; refs juggled on the return stack, like patch) ---
\ the flag test+drop uses lea for the rbp step so the flag's ZF survives to #jz,
\ if ( flag -- )    : drop flag; jump past the true branch if it was 0
: if     rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea, $cafebabe #jz, r> 'c >r >r ; immediate
\ then ( -- )       : resolve the pending forward jump to here (resolve inlined)
: then   r> 'c r@ - 'code -4 + r> + imm32! >r ; immediate
\ else ( -- )       : jump past the false branch; aim the if-jump at the false branch
: else   $cafebabe #jmp, r> 'c r@ - 'code -4 + r> + imm32! 'c >r >r ; immediate
\ begin ( -- )      : mark a backward target
: begin  r> 'c >r >r ; immediate
\ again ( -- )      : unconditional jump back to begin
: again  r> r@ 'c 5 + - #jmp, r> drop >r ; immediate
\ until ( flag -- ) : drop flag; jump back to begin if it was 0
: until  rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea, r> r@ 'c 6 + - #jz, r> drop >r ; immediate
\ while ( flag -- ) : drop flag; jump out of the loop if it was 0 (ref above begin)
: while  rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea, $cafebabe #jz, r> 'c >r >r ; immediate
\ repeat ( -- )     : jump back to begin; resolve the while exit to here
: repeat r> r> r@ 'c 5 + - #jmp, r> drop dup 'c swap - swap 'code + -4 + imm32! >r ; immediate

\ --- counted loops : a (limit index) pair lives on the return stack ---
\ runtime layout from rsp:  [rsp]=index [rsp+8]=limit  (next loop out at +16/+24)
\ do ( limit index -- ) : move the pair to the return stack, mark the loop top
: do   rcx -8 [rbp] mov, rcx push, rax push, rax -16 [rbp] mov, rbp -16 #add, r> 'c >r >r ; immediate
\ loop ( -- ) : index++ ; back while index <> limit ; else drop the pair
: loop   rcx 0 [rsp] mov, rcx inc, 0 [rsp] rcx mov, rcx 8 [rsp] cmp,
         r> r@ 'c 6 + - #jne, r> drop rsp 16 #add, >r ; immediate
\ +loop ( n -- ) : index += n ; back unless it crossed limit ; else drop the pair
\ crossed = sign( (old-limit) xor (new-limit) ) ; jns loops while not crossed
: +loop  rcx rax mov, rax -8 [rbp] mov, rbp -8 #add,
         r8 0 [rsp] mov, r9 r8 mov, r8 8 [rsp] sub, r9 rcx add, 0 [rsp] r9 mov,
         r9 8 [rsp] sub, r8 r9 xor,
         r> r@ 'c 6 + - #jns, r> drop rsp 16 #add, >r ; immediate
\ loop index access (inline push from the return stack)
: i    0 [rbp] rax mov, rbp 8 #add, rax 0  [rsp] mov, ; immediate	\ -- inner index
: i'   0 [rbp] rax mov, rbp 8 #add, rax 8  [rsp] mov, ; immediate	\ -- inner limit
: j    0 [rbp] rax mov, rbp 8 #add, rax 16 [rsp] mov, ; immediate	\ -- outer index
: j'   0 [rbp] rax mov, rbp 8 #add, rax 24 [rsp] mov, ; immediate	\ -- outer limit
\ unloop ( -- ) : discard the innermost loop pair (before an early exit)
: unloop rsp 16 #add, ; immediate

\ --- case / of / endof / endcase (immediate; same return-stack juggle) ---
\ the test value sits on the data stack.  an of..endof is literally an if..else;
\ case leaves a 0 sentinel on the return stack; each endof leaves its exit jump
\ there too; endcase drops the test and resolves every exit jump (down to the
\ sentinel) to the point just past that drop -- so a matched of skips the drop.
\ case ( -- ) : push the sentinel (no code emitted)
: case r> 0 >r >r ; immediate
\ of ( test x -- test | ) : if test=x, drop both and fall into the body; else drop
\ x, keep test, jump past the body (ref left for endof).  ZF survives the x-drop
\ through the lea, as in if.
: of  -8 [rbp] rax cmp, rax -8 [rbp] mov, rbp -8 [rbp] lea, $cafebabe #jnz,
      r> 'c >r >r
      rax -8 [rbp] mov, rbp -8 #add, ; immediate
\ endof ( -- ) : jump past endcase (ref left for endcase), resolve the of jump to
\ here.  identical to else.
: endof $cafebabe #jmp, r> 'c r@ - 'code -4 + r> + imm32! 'c >r >r ; immediate
\ endcase ( -- ) : drop the test, then resolve every pending endof jump (popping
\ refs until the 0 sentinel) to here (just past the drop).
: endcase
    rax -8 [rbp] mov, rbp -8 #add,	\ emit: drop the test value
    r> 'c				\ RA -> data ; target = here  ( RA target )
    begin r> ?dup while			\ pop refs until the 0 sentinel
        over over - swap 'code + 4 - imm32!	\ resolve this ref to target
    repeat
    drop >r ; immediate			\ drop target, restore RA

\ exit ( -- ) : compile an early return into the current body
: exit ret, ; immediate

