
\ asm.f
\ x86-64 assembler
\ Invert all bits.
: ~ invert ;

\ Compute bitwise AND.
: & and ;

\ Compute bitwise OR.
: | or ;

\ Compute bitwise XOR.
: ^ xor ;

\ Test membership in an unsigned interval.
: >< within ;

\ The host or kernel supplies 'c and 'code with the shared emission cursor.
: ,c ( c -- ) 'c 'code + c! 'c 1 + to 'c ;

\ Emit an 8-bit immediate.
: imm8, ,c ;

\ Emit a little-endian 16-bit immediate.
: imm16, dup $ff & ,c 8 rshift ,c ;

\ Emit a little-endian 32-bit immediate.
: imm32, dup $ff & ,c
	8 rshift dup $ff & ,c
	8 rshift dup $ff & ,c
	8 rshift $ff & ,c ;

\ Store a 32-bit displacement at an absolute address.
: imm32! ( n a -- ) l! ;

\ Emit the immediate using the 32-bit emitters.
: imm64, imm32, imm32, ;

\ Test whether an integer fits in a signed byte.
: short? -128 128 within ;

\ Test whether an integer needs more than a signed byte.
: long? short? 0= ;

\ Track the current REX prefix bits.
0 value rex

\ Track the ModR/M addressing mode.
0 value modb

\ Track the optional SIB byte.
0 value sib

\ Track the pending memory displacement.
0 value disp

\ Track whether an 8-bit displacement is pending.
0 value imm8?

\ Track whether a 32-bit displacement is pending.
0 value imm32?

\ Track the wide immediate state.
0 value imm64?

\ reset the
\ Reset instruction prefix, operand, and displacement state.
: nexti 0 to modb 0 to rex 0 to sib 0 to disp 0 to imm8? 0 to imm32? 0 to imm64? ;

\ Set the REX.W operand-width bit.
: .w! rex 8 | to rex ;

\ Set the REX.B register-extension bit.
: .b! rex 1 | to rex ;

\ Set the REX.R register-extension bit.
: .r! rex 4 | to rex ;

\ Extend the REX.B bit for a high register.
: .b? dup 8 & if .b! then ;

\ REX.R extends the modrm reg field. A memory dest encodes the base in
\ r/m, and [r8]-[r15] already set REX.B, so bit 3 of a memory operand
\ must not also set REX.R. That bit is the base register, not the reg field.
: .r? over dup $80 & if drop else 8 & if .r! then then ;

\ Emit and clear the current REX prefix.
: rex, $40 rex | ,c 0 to rex ;  	\ we're always wide for now

\ Return the assembler register code for R15.
: r15 $f ;

\ Return the assembler register code for R14.
: r14 $e ;

\ Return the assembler register code for R13.
: r13 $d ;

\ Return the assembler register code for R12.
: r12 $c ;

\ Return the assembler register code for R11.
: r11 $b ;

\ Return the assembler register code for R10.
: r10 $a ;

\ Return the assembler register code for R9.
: r9  9  ;

\ Return the assembler register code for R8.
: r8  8  ;

\ Return the assembler register code for RDI.
: rdi 7 ;

\ Return the assembler register code for RSI.
: rsi 6 ;

\ Return the assembler register code for RBP.
: rbp 5 ;

\ Return the assembler register code for RSP.
: rsp 4 ;

\ Return the assembler register code for RBX.
: rbx 3 ;

\ Return the assembler register code for RDX.
: rdx 2 ;

\ Return the assembler register code for RCX.
: rcx 1 ;

\ Return the assembler register code for RAX.
: rax 0 ;

\ Select indirect addressing without an explicit displacement.
: mod00 0   to modb ;

\ Select an 8-bit displacement.
: mod01 $40 to modb ;

\ Select a 32-bit displacement.
: mod10 $80 to modb ;

\ Select register addressing.
: mod11 $C0 to modb ;

\ Save an 8-bit displacement and select its addressing mode.
: imm8 ( n -- ) mod01 1 to imm8? to disp ;

\ Save a 32-bit displacement and select its addressing mode.
: imm32 ( n -- ) mod10 1 to imm32? to disp ;

\ Choose the displacement width for a memory operand.
: imm? ( offset - ) dup short? if imm8 else imm32 then ;

\ Mark an operand as memory.
: mem $80 | ;

\ Test whether an operand denotes memory.
: mem? dup $80 & ;

\ Test whether both operands are registers.
: rr? over $80 & over $80 & | 0= ;

\ Select the stack-base SIB encoding.
: .sib! $24 to sib ;

\ Emit and clear a pending SIB byte.
: sib? sib if sib ,c then 0 to sib ;

\ Form a memory operand based on RAX.
: [rax] ( offset -- rm ) imm? rax mem ;

\ Form a memory operand based on RCX.
: [rcx] ( offset -- rm ) imm? rcx mem ;

\ Form a memory operand based on RDX.
: [rdx] ( offset -- rm ) imm? rdx mem ;

\ Form a memory operand based on RBX.
: [rbx] ( offset -- rm ) imm? rbx mem ;

\ Form a memory operand based on RBP.
: [rbp] ( offset -- rm ) imm? rbp mem ;

\ Form a memory operand based on RSP.
: [rsp] ( offset -- rm ) imm? .sib! rsp mem ;

\ Form a memory operand based on RSI.
: [rsi] ( offset -- rm ) imm? rsi mem ;

\ Form a memory operand based on RDI.
: [rdi] ( offset -- rm ) imm? rdi mem ;

\ Form a memory operand based on R8.
: [r8]  ( offset -- rm ) imm? .b! r8 mem ;

\ Form a memory operand based on R9.
: [r9]  ( offset -- rm ) imm? .b! r9 mem ;

\ Form a memory operand based on R10.
: [r10] ( offset -- rm ) imm? .b! r10 mem ;

\ Form a memory operand based on R11.
: [r11] ( offset -- rm ) imm? .b! r11 mem ;

\ Form a memory operand based on R12.
: [r12] ( offset -- rm ) imm? .sib! .b! r12 mem ;

\ Form a memory operand based on R13.
: [r13] ( offset -- rm ) imm? .b! r13 mem ;

\ Form a memory operand based on R14.
: [r14] ( offset -- rm ) imm? .b! r14 mem ;

\ Form a memory operand based on R15.
: [r15] ( offset -- rm ) imm? .b! r15 mem ;

\ Extract the low three register bits.
: rm  7 & ;

\ Position a register code in the ModR/M reg field.
: reg rm 3 lshift ;

\ Emit ModR/M, SIB, and displacement bytes.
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

\ Emit the jmp instruction encoding.
: jmp, ( reg -- )
	0 to rex dup 8 & if .b! rex, then
	$ff ,c mod11 4 modr/m ;

\ E8 opcode byte, then rel32
: #call, ( imm32 - ) $e8 ,c imm32, ; 	\ E8 opcode byte, then rel32

\ E9 opcode byte, then rel32
: #jmp,  ( imm32 - ) $e9 ,c imm32, ; 	\ E9 opcode byte, then rel32

\ Emit the #js instruction encoding.
: #js,  ( imm32 - ) $0f ,c $88 ,c imm32, ;

\ Emit the #jns instruction encoding.
: #jns, ( imm32 - ) $0f ,c $89 ,c imm32, ;

\ Same opcode as #jz,
: #je,  ( imm32 - ) $0f ,c $84 ,c imm32, ; 	\ same opcode as #jz,

\ Emit the #jz instruction encoding.
: #jz,  ( imm32 - ) $0f ,c $84 ,c imm32, ;

\ Same opcode as #jnz,
: #jne, ( imm32 - ) $0f ,c $85 ,c imm32, ; 	\ same opcode as #jnz,

\ Emit the #jnz instruction encoding.
: #jnz, ( imm32 - ) $0f ,c $85 ,c imm32, ;

\ Emit the #jge instruction encoding.
: #jge, ( imm32 - ) $0f ,c $8d ,c imm32, ;

\ Emit the #jg instruction encoding.
: #jg,  ( imm32 - ) $0f ,c $8f ,c imm32, ;

\ Emit the #jle instruction encoding.
: #jle, ( imm32 - ) $0f ,c $8e ,c imm32, ;

\ Emit the #jl instruction encoding.
: #jl,  ( imm32 - ) $0f ,c $8c ,c imm32, ;

\ Unsigned below (<)
: #jb,  ( imm32 - ) $0f ,c $82 ,c imm32, ; 	\ unsigned below (<)

\ Unsigned above-or-equal (>=)
: #jae, ( imm32 - ) $0f ,c $83 ,c imm32, ; 	\ unsigned above-or-equal (>=)

\ Hold the first instruction operand.
0 value op1

\ Hold the second instruction operand.
0 value op2

\ Encode a two-operand integer instruction.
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

\ Hold the alternate instruction opcode.
0 value op3

\ Encode a two-operand instruction with an immediate.
: #alu2 ( reg n op1 op2 op3 -- )
	to op3 to op2 to op1 >r .b? .w! rex, r>
	dup imm?
	short? if op1 else op2 then
	,c mod11 op3 modr/m ;

\ Encode a single-operand instruction.
: alu1 ( reg f -- ) to op1 to op2 .b? .w! rex, op2 ,c mod11 op1 modr/m ;

\ Emit the mov instruction encoding.
: mov, ( dst src -- ) $8b $89 alu2 ;

\ One 64-bit immediate, and REX.B when the register is r8-r15.
: #mov, ( reg n -- )
	>r 0 to rex .b? .w! rex, rm $B8 + ,c
	r> 8 0 do dup $ff & ,c 8 rshift loop drop ;

\ RIP-relative address load. The displacement is relative to the seven-byte
\ instruction end; offset7 supplies it while the enclosing fragment assembles.
: #lea, ( reg disp32 -- )
	>r 0 to rex dup 8 & if .r! then .w! rex,
	$8d ,c reg 5 | ,c r> imm32, nexti ;

\ Emit the add instruction encoding.
: add,  ( dst src -- )   3   1 alu2 ;

\ Emit the sub instruction encoding.
: sub,  ( dst src -- ) $2b $29 alu2 ;

\ Emit the and instruction encoding.
: and,  ( dst src -- ) $23 $21 alu2 ;

\ Emit the or instruction encoding.
: or,   ( dst src -- ) $0b $09 alu2 ;

\ Emit the xor instruction encoding.
: xor,  ( dst src -- ) $33 $31 alu2 ;

\ Emit the test instruction encoding.
: test, ( dst src -- ) $85 $85 alu2 ;

\ Emit the cmp instruction encoding.
: cmp,  ( dst src -- ) $3b $39 alu2 ;

\ Emit the xchg instruction encoding.
: xchg, ( dst src -- ) $87 $87 alu2 ;

\ Emit the #add instruction encoding.
: #add, ( reg n -- ) $83 $81 0 #alu2 ;

\ Emit the #or instruction encoding.
: #or,  ( reg n -- ) $83 $81 1 #alu2 ;

\ Emit the #and instruction encoding.
: #and, ( reg n -- ) $83 $81 4 #alu2 ;

\ Emit the #sub instruction encoding.
: #sub, ( reg n -- ) $83 $81 5 #alu2 ;

\ Emit the #xor instruction encoding.
: #xor, ( reg n -- ) $83 $81 6 #alu2 ;

\ Emit the #sar instruction encoding.
: #sar, ( reg n -- ) $c1 $c1 7 #alu2 ;

\ Emit the #sal instruction encoding.
: #sal, ( reg n -- ) $c1 $c1 4 #alu2 ;

\ Emit the #shr instruction encoding.
: #shr, ( reg n -- ) $c1 $c1 5 #alu2 ;

\ Emit the #shl instruction encoding.
: #shl, ( reg n -- ) $c1 $c1 4 #alu2 ;

\ Emit the #cmp instruction encoding.
: #cmp, ( reg n -- ) $83 $81 7 #alu2 ;

\ Emit the lea instruction encoding.
: lea, ( dst mem -- ) $8d $8d alu2 ;

\ No REX.W. Byte and dword forms used by c! and l!.
: alu2n ( dst src op1 op2 -- )
	to op2 to op1 .b? .r? rex,
	rr? if mod11 then
	mem? if swap op1 else op2 then ,c
	modr/m ;

\ Emit the movb instruction encoding.
: movb, ( dst src -- ) $8a $88 alu2n ;

\ Emit the movl instruction encoding.
: movl, ( dst src -- ) $8b $89 alu2n ;

\ Emit the inc instruction encoding.
: inc,  ( reg - ) $ff 0 alu1 ;

\ Emit the dec instruction encoding.
: dec,  ( reg - ) $ff 1 alu1 ;

\ Emit the not instruction encoding.
: not,  ( reg - ) $f7 2 alu1 ;

\ Emit the neg instruction encoding.
: neg,  ( reg - ) $f7 3 alu1 ;

\ Shl reg, cl
: shl,  ( reg - ) $d3 4 alu1 ; 		\ shl reg, cl

\ Shr reg, cl
: shr,  ( reg - ) $d3 5 alu1 ; 		\ shr reg, cl

\ Emit the mul instruction encoding.
: mul,  ( reg - ) $f7 4 alu1 ;

\ Emit the imul instruction encoding.
: imul, ( reg - ) $f7 5 alu1 ;

\ Emit the div instruction encoding.
: div,  ( reg - ) $f7 6 alu1 ;

\ Emit the idiv instruction encoding.
: idiv, ( reg - ) $f7 7 alu1 ;

\ Emit the push instruction encoding.
: push, ( reg -- )
	0 to rex dup 8 & if .b! rex, then rm $50 + ,c ;

\ Emit the pop instruction encoding.
: pop, ( reg -- )
	0 to rex dup 8 & if .b! rex, then rm $58 + ,c ;

\ Emit the #test instruction encoding.
: #test, ( n reg - ) .w! rex, $f7 ,c mod11 0 modr/m imm32, ;

\ Emit the nop instruction encoding.
: nop,     ( - ) $90 ,c ;

\ Emit the ret instruction encoding.
: ret,     ( - ) $c3 ,c ;

\ Emit the syscall instruction encoding.
: syscall, ( - ) $0f ,c $05 ,c ;

\ Emit the cqo instruction encoding.
: cqo,     ( - ) .w! rex, $99 ,c ;

\ Cmp byte [rsi],[rdi]; advance rsi,rdi
: cmpsb,   ( - ) $a6 ,c ; 		\ cmp byte [rsi],[rdi]; advance rsi,rdi

\ Copy byte [rsi]->[rdi]; advance rsi,rdi
: movsb,   ( - ) $a4 ,c ; 		\ copy byte [rsi]->[rdi]; advance rsi,rdi

\ Store al at [rdi]; advance rdi
: stosb,   ( - ) $aa ,c ; 		\ store al at [rdi]; advance rdi

\ Repeat prefix (rcx--); F3 = rep for stos / repe for cmps
: repe,    ( - ) $f3 ,c ; 		\ repeat prefix (rcx--); F3 = rep for stos / repe for cmps

\ Direction flag = forward
: cld,     ( - ) $fc ,c ; 		\ direction flag = forward

\ set al to 0/1 on a signed condition, and zero-extend al into rax; used to
\ build forth flags (-1 true / 0 false): cmp ... , set.. , movzxb, neg
: sete,   ( - ) $0f ,c $94 ,c $c0 ,c ; 	\ al = (ZF)        : equal

\ Al = (~ZF)       : not equal
: setne,  ( - ) $0f ,c $95 ,c $c0 ,c ; 	\ al = (~ZF)       : not equal

\ Al = (CF)        : unsigned <
: setb,   ( - ) $0f ,c $92 ,c $c0 ,c ; 	\ al = (CF)        : unsigned <

\ Al = (SF<>OF)    : signed <
: setl,   ( - ) $0f ,c $9c ,c $c0 ,c ; 	\ al = (SF<>OF)    : signed <

\ Al = (ZF|SF<>OF) : signed <=
: setle,  ( - ) $0f ,c $9e ,c $c0 ,c ; 	\ al = (ZF|SF<>OF) : signed <=

\ Al = signed >
: setg,   ( - ) $0f ,c $9f ,c $c0 ,c ; 	\ al = signed >

\ Al = signed >=
: setge,  ( - ) $0f ,c $9d ,c $c0 ,c ; 	\ al = signed >=

\ Movzx rax, al
: movzxb, ( - ) $48 ,c $0f ,c $b6 ,c $c0 ,c ; 	\ movzx rax, al

\ RIP at instruction end minus our offset within the output image gives its
\ runtime base. The displacement contains no preferred ELF load address.
: org, ( -- )
    'c 'code + assembly-origin - 7 + negate >r
    $48 ,c $8d ,c $1d ,c r> imm32, ;

\ --- x87 fpu (for fmath): values live on the FPU register stack ST(0)-ST(7) ---
\ fixed-opcode forms:
: faddp,  ( - ) $de ,c $c1 ,c ; 	\ st(1) += st(0), pop

\ St(1) -= st(0), pop   (st(1)-st(0))
: fsubp,  ( - ) $de ,c $e9 ,c ; 	\ st(1) -= st(0), pop   (st(1)-st(0))

\ St(1) *= st(0), pop
: fmulp,  ( - ) $de ,c $c9 ,c ; 	\ st(1) *= st(0), pop

\ St(1) /= st(0), pop   (st(1)/st(0))
: fdivp,  ( - ) $de ,c $f9 ,c ; 	\ st(1) /= st(0), pop   (st(1)/st(0))

\ St(1) = st(0)/st(1), pop
: fdivrp, ( - ) $de ,c $f1 ,c ; 	\ st(1) = st(0)/st(1), pop

\ Fadd st(0), st(0)
: faddst, ( - ) $d8 ,c $c0 ,c ; 	\ fadd st(0), st(0)

\ Emit the fsqrt instruction encoding.
: fsqrt,  ( - ) $d9 ,c $fa ,c ;

\ Emit the fabs instruction encoding.
: fabs,   ( - ) $d9 ,c $e1 ,c ;

\ Emit the fchs instruction encoding.
: fchs,   ( - ) $d9 ,c $e0 ,c ;

\ Emit the fld1 instruction encoding.
: fld1,   ( - ) $d9 ,c $e8 ,c ;

\ Emit the fldz instruction encoding.
: fldz,   ( - ) $d9 ,c $ee ,c ;

\ Emit the fldpi instruction encoding.
: fldpi,  ( - ) $d9 ,c $eb ,c ;

\ Emit the fldl2t instruction encoding.
: fldl2t, ( - ) $d9 ,c $e9 ,c ;

\ Emit the fldl2e instruction encoding.
: fldl2e, ( - ) $d9 ,c $ea ,c ;

\ Emit the fldlg2 instruction encoding.
: fldlg2, ( - ) $d9 ,c $ec ,c ;

\ Emit the fldln2 instruction encoding.
: fldln2, ( - ) $d9 ,c $ed ,c ;

\ ST(i)-indexed forms:
: fld-st,  ( i - ) $d9 ,c $c0 + ,c ; 	\ fld st(i)

\ Fxch st(i)
: fxch,    ( i - ) $d9 ,c $c8 + ,c ; 	\ fxch st(i)

\ Fstp st(i)
: fstp-st, ( i - ) $dd ,c $d8 + ,c ; 	\ fstp st(i)

\ memory forms (reg field = /digit, r/m = the [reg] operand; no REX so rax/rbp):
: fmem,    ( mem digit op - ) >r rex if rex, then r> ,c modr/m ;

\ Fld   qword [mem]
: fld-d,   ( mem - ) 0 $dd fmem, ; 	\ fld   qword [mem]

\ Fstp  qword [mem]
: fstp-d,  ( mem - ) 3 $dd fmem, ; 	\ fstp  qword [mem]

\ Fld   dword [mem]
: fld-s,   ( mem - ) 0 $d9 fmem, ; 	\ fld   dword [mem]

\ Fstp  dword [mem]
: fstp-s,  ( mem - ) 3 $d9 fmem, ; 	\ fstp  dword [mem]

\ Fild  qword [mem]
: fild-d,  ( mem - ) 5 $df fmem, ; 	\ fild  qword [mem]

\ Fistp qword [mem]
: fistp-d, ( mem - ) 7 $df fmem, ; 	\ fistp qword [mem]

\ Examine ST(0) -> C3:C0
: fxam,     ( - ) $d9 ,c $e5 ,c ; 	\ examine ST(0) -> C3:C0

\ Compare ST(0) with 0.0
: ftst,     ( - ) $d9 ,c $e4 ,c ; 	\ compare ST(0) with 0.0

\ Compare ST(0),ST(1), pop both
: fcompp,   ( - ) $de ,c $d9 ,c ; 	\ compare ST(0),ST(1), pop both

\ Fnstsw ax  (status word -> ax)
: fstsw-ax, ( - ) $df ,c $e0 ,c ; 	\ fnstsw ax  (status word -> ax)

\ Round ST(0) to integer (current mode)
: frndint,  ( - ) $d9 ,c $fc ,c ; 	\ round ST(0) to integer (current mode)

\ Fnstcw word [mem]
: fstcw,    ( mem - ) 7 $d9 fmem, ; 	\ fnstcw word [mem]

\ Fldcw  word [mem]
: fldcw,    ( mem - ) 5 $d9 fmem, ; 	\ fldcw  word [mem]

\ Save and reset the x87 state in a 108-byte native call frame.
: fnsave, ( mem -- ) 6 $dd fmem, ;

\ Restore the x87 state without changing XMM return registers.
: frstor, ( mem -- ) 4 $dd fmem, ;

\ Save the x87 environment and tag word in a 28-byte buffer.
: fnstenv, ( mem -- ) 6 $d9 fmem, ;

\ Restore the x87 environment after inspecting the tag word.
: fldenv, ( mem -- ) 4 $d9 fmem, ;

\ Reset the x87 state without waiting for pending exceptions.
: fninit, $db ,c $e3 ,c ;

\ Call R11 with register arguments while preserving x87 values and native RSP.
: ccall,
    r10 rsp mov, rsp -16 #and, rsp 128 #sub, 0 [rsp] r10 mov,
    16 [rsp] fnsave, 16 [rsp] fldcw, r11 call,
    16 [rsp] frstor, rsp 0 [rsp] mov, ;

\ Sized integer moves and scalar SSE instructions.
: movw, ( dst src -- ) $66 ,c $8b $89 alu2n ; 	\ 16-bit mov (operand-size prefix before REX)

\ load-form sized moves: dst is always the register (reg field), src the r/m.
\ (alu2's store convention gives the wrong operand roles for these, so direct.)
: movsxd, ( dst src -- )			\ dst(r64) <- sign-extend src(r/m32) ; REX.W 63 /r
	over 8 & if .r! then  dup 8 & if .b! then
	.w! rex, $63 ,c
	dup $80 & 0= if mod11 then  swap modr/m ;

\ Dst(r64) <- zero-extend src(r/m16) ; REX.W 0F B7 /r
: movzxw, ( dst src -- )			\ dst(r64) <- zero-extend src(r/m16) ; REX.W 0F B7 /r
	over 8 & if .r! then  dup 8 & if .b! then
	.w! rex, $0f ,c $b7 ,c
	dup $80 & 0= if mod11 then  swap modr/m ;

\ --- SSE / xmm (scalar) : the C FFI float path (x87 <-> memory <-> xmm) ---
\ only xmm0-7 matter (the ABI's float arg/result registers).  movsd/movss move
\ between an xmm reg and an xmm/memory operand; x87 values are staged through
\ memory (fstp-d/-s then movsd/movss), so no direct fpu<->xmm move is needed.
: xmm0 0 ;

\ Return the assembler register code for XMM1.
: xmm1 1 ;

\ Return the assembler register code for XMM2.
: xmm2 2 ;

\ Return the assembler register code for XMM3.
: xmm3 3 ;

\ Return the assembler register code for XMM4.
: xmm4 4 ;

\ Return the assembler register code for XMM5.
: xmm5 5 ;

\ Return the assembler register code for XMM6.
: xmm6 6 ;

\ Return the assembler register code for XMM7.
: xmm7 7 ;

\ Emit REX only when a bit is set (xmm0-7 need none)
: ?rex, ( - ) rex if rex, then ; 	\ emit REX only when a bit is set (xmm0-7 need none)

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

\ Scalar double  (F2 0F 10/11)
: movsd, ( dst src -- ) $f2 $10 $11 sse, ; 	\ scalar double  (F2 0F 10/11)

\ Scalar single  (F3 0F 10/11)
: movss, ( dst src -- ) $f3 $10 $11 sse, ; 	\ scalar single  (F3 0F 10/11)

\ Compiler references are absolute code addresses on the data stack. They may
\ survive dispatcher calls; machine return addresses are never rearranged.
\ Patching is ordinary assembly work, so it runs when scratch executes.
: mark ( -- ref ) 'c code-origin + ;

\ Reserve a forward relative-branch displacement.
: patch ( -- ref ) $e9 ,c $cafebabe imm32, mark ;

\ Resolve a forward branch to the current emission cursor.
: resolve ( ref -- ) mark over - swap 4 - imm32! ;

\ offset / offset6 parse now and calculate displacement when scratch runs.
\ They are supplied by the bootstrap or kernel.
\ Case references use a zero sentinel below the pending endof jumps.
\ Define endcase before replacing begin/while/repeat, so its own drain loop
\ compiles with the existing host or core control words.
: case ( -- sentinel ) 0 ; immediate

\ Compile a case comparison and its conditional skip.
: of ( -- ref )
	-8 [rbp] rax cmp, rax -8 [rbp] mov, rbp -8 [rbp] lea, $cafebabe #jnz,
	mark
	rax -8 [rbp] mov, rbp -8 #add, ; immediate

\ Compile a case exit and resolve the current clause skip.
: endof ( ref -- ref ) $cafebabe #jmp, mark swap resolve ; immediate

\ Resolve the accumulated case exits and discard the selector.
: endcase ( sentinel refs -- )
	rax -8 [rbp] mov, rbp -8 #add,
	begin ?dup while resolve repeat ; immediate

\ Immediate control words emit code and keep only references on the data stack.
\ lea preserves the tested runtime flag while the emitted code drops it.
: if ( -- ref )
	rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea,
	$cafebabe #jz, mark ; immediate

\ Resolve a conditional branch to the current emission cursor.
: then ( ref -- ) resolve ; immediate

\ Emit an alternate branch and resolve the preceding conditional.
: else ( ref -- ref ) $cafebabe #jmp, mark swap resolve ; immediate

\ Remember the current emission cursor as a loop reference.
: begin ( -- ref ) mark ; immediate

\ Emit an unconditional branch back to a loop reference.
: again ( ref -- ) mark 5 + - #jmp, ; immediate

\ Branch back to the loop reference while the flag is false.
: until ( ref -- )
	rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea,
	mark 6 + - #jz, ; immediate

\ Emit a conditional loop exit and retain the loop reference.
: while ( -- ref )
	rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea,
	$cafebabe #jz, mark ; immediate

\ Branch back to the loop reference and resolve its exit.
: repeat ( begin-ref exit-ref -- ) swap mark 5 + - #jmp, resolve ; immediate

\ --- counted loops : a (limit index) pair lives on the return stack ---
\ runtime layout from rsp:  [rsp]=index [rsp+8]=limit  (next loop out at +16/+24)
\ do ( -- ref ) : emit moving runtime (limit index) to the return stack; mark the body
: do   rcx -8 [rbp] mov, rcx push, rax push, rax -16 [rbp] mov, rbp -16 #add, mark ; immediate

\ loop ( ref -- ) : emit index++ and the back edge, then discard the runtime pair
: loop   rcx 0 [rsp] mov, rcx inc, 0 [rsp] rcx mov, rcx 8 [rsp] cmp,
         mark 6 + - #jne, rsp 16 #add, ; immediate

\ +loop ( ref -- ) : emit consuming runtime n, stepping the index, and testing the limit
\ crossed = sign( (old-limit) xor (new-limit) ) ; jns loops while not crossed
: +loop  rcx rax mov, rax -8 [rbp] mov, rbp -8 #add,
         r8 0 [rsp] mov, r9 r8 mov, r8 8 [rsp] sub, r9 rcx add, 0 [rsp] r9 mov,
         r9 8 [rsp] sub, r8 r9 xor,
         mark 6 + - #jns, rsp 16 #add, ; immediate

\ loop index access (inline push from the return stack)
: i    0 [rbp] rax mov, rbp 8 #add, rax 0  [rsp] mov, ; immediate	\ -- inner index

\ Copy the innermost counted-loop limit.
: i'   0 [rbp] rax mov, rbp 8 #add, rax 8  [rsp] mov, ; immediate	\ -- inner limit

\ Copy the next outer counted-loop index.
: j    0 [rbp] rax mov, rbp 8 #add, rax 16 [rsp] mov, ; immediate	\ -- outer index

\ Copy the next outer counted-loop limit.
: j'   0 [rbp] rax mov, rbp 8 #add, rax 24 [rsp] mov, ; immediate	\ -- outer limit

\ unloop ( -- ) : discard the innermost loop pair (before an early exit)
: unloop rsp 16 #add, ; immediate

\ exit ( -- ) : compile an early return into the current body
: exit ret, ; immediate
