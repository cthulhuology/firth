\ asm.f
\ x86-64 assembler

: ~ not ;
: & and ;
: | or ;
: ^ xor ;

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
: #jz,  ( imm32 - ) $0f ,c $84 ,c imm32, ;
: #jnz, ( imm32 - ) $0f ,c $85 ,c imm32, ;
: #jge, ( imm32 - ) $0f ,c $8d ,c imm32, ;
: #jg,  ( imm32 - ) $0f ,c $8f ,c imm32, ;
: #jle, ( imm32 - ) $0f ,c $8e ,c imm32, ;
: #jl,  ( imm32 - ) $0f ,c $8c ,c imm32, ;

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
: org,     ( -- ) $48 ,c $8d ,c $05 ,c  $f9ffffff imm32, ;	\ lea rbx,[rip-7]

\ TBD if these work
\ jump patching
: patch 0 ' execute 'c 4 - >r ; immediate
: resolve r> 'c over - swap imm32! ; immediate
: offset 'c ' - ; immediate 

