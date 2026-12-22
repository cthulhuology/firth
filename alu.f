\ alu.f
\
\ core operators for forth
\
\ immediate *compiling* words: running one inlines its machine code at the
\ cursor by calling the asm.f mnemonics directly.  conventions:
\   tos = rax
\   data stack = rbp, grows UP ; nos = [rbp-8] ; push = [rbp]=rax then rbp+=8
\   return stack = rsp (the x86 machine stack), grows DOWN

\ --- data stack ---
: dup  0 [rbp] rax mov, rbp 8 #add, ; immediate				\ a -- a a
: drop rax -8 [rbp] mov, rbp -8 #add, ; immediate			\ a --
: swap rax -8 [rbp] xchg, ; immediate					\ a b -- b a
: over 0 [rbp] rax mov, rax -8 [rbp] mov, rbp 8 #add, ; immediate	\ a b -- a b a

\ --- return stack (rsp, grows down) ; keep >r / r> balanced before ; ---
: >r  rax push, rax -8 [rbp] mov, rbp -8 #add, ; immediate		\ a --  (R: -- a)
: r>  0 [rbp] rax mov, rax pop, rbp 8 #add, ; immediate			\ -- a  (R: a --)
: r@  0 [rbp] rax mov, rax 0 [rsp] mov, rbp 8 #add, ; immediate		\ -- a  (R: a -- a)
: @r  0 [rbp] rax mov, rax rsp mov, rbp 8 #add, ; immediate		\ -- rsp

\ --- arithmetic (signed; result in tos, nos nipped) ---
: +  rax -8 [rbp] add, rbp -8 #add, ; immediate				\ a b -- a+b
: -  rax -8 [rbp] sub, rax neg, rbp -8 #add, ; immediate		\ a b -- a-b
: *  rcx -8 [rbp] mov, rcx imul, rbp -8 #add, ; immediate		\ a b -- a*b
: /  rcx rax mov, rax -8 [rbp] mov, cqo, rcx idiv, rbp -8 #add, ; immediate  \ a b -- a/b

\ --- logic ( & | ^ ~ in asm.f already alias these ) ---
: and rax -8 [rbp] and, rbp -8 #add, ; immediate			\ a b -- a&b
: or  rax -8 [rbp] or,  rbp -8 #add, ; immediate			\ a b -- a|b
: xor rax -8 [rbp] xor, rbp -8 #add, ; immediate			\ a b -- a^b
: not rax not, ; immediate						\ a -- ~a

\ --- shifts (count is tos) ; << >> are synonyms for lshift rshift ---
: lshift rcx rax mov, rax -8 [rbp] mov, rax shl, rbp -8 #add, ; immediate  \ a n -- a<<n
: rshift rcx rax mov, rax -8 [rbp] mov, rax shr, rbp -8 #add, ; immediate  \ a n -- a>>n
: <<     rcx rax mov, rax -8 [rbp] mov, rax shl, rbp -8 #add, ; immediate  \ a n -- a<<n
: >>     rcx rax mov, rax -8 [rbp] mov, rax shr, rbp -8 #add, ; immediate  \ a n -- a>>n

\ --- stores (value is nos, address is tos) ---
: c!  rcx -8 [rbp] mov, 0 [rax] rcx movb, rax -16 [rbp] mov, rbp -16 #add, ; immediate  \ c a --
: l!  rcx -8 [rbp] mov, 0 [rax] rcx movl, rax -16 [rbp] mov, rbp -16 #add, ; immediate  \ n a --

\ --- negate ---
: neg    rax neg, ; immediate						\ a -- -a
: negate rax neg, ; immediate						\ a -- -a  (alias)

\ --- comparisons (signed; leave -1 on true, 0 on false) ---
\ cmp a,b -> set al per condition -> movzx rax,al (0/1) -> neg rax (0/-1) -> nip
: =  -8 [rbp] rax cmp, sete,  movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag
: <> -8 [rbp] rax cmp, setne, movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag
: <  -8 [rbp] rax cmp, setl,  movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag
: <= -8 [rbp] rax cmp, setle, movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag
: >  -8 [rbp] rax cmp, setg,  movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag
: >= -8 [rbp] rax cmp, setge, movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag

\ within ( test low high -- flag ) : true iff low <= test < high (unsigned-
\ circular, as ANS): (test - low) u< (high - low).  asm.f's >< is shorthand.
: within
    rcx rax mov, rcx -8 [rbp] sub,	\ rcx = high - low
    rax -16 [rbp] mov, rax -8 [rbp] sub,	\ rax = test - low
    rax rcx cmp, setb, movzxb, rax neg,	\ flag = (test-low) u< (high-low)
    rbp -16 #add,			\ drop low and test, leave flag
; immediate

\ ====================================================================
\ extended core vocabulary (for the ffi.f port; see ffi-port.md)
\ ====================================================================

\ --- more stack words ---
: nip   rbp -8 #add, ; immediate					\ a b -- b
: 2drop rax -16 [rbp] mov, rbp -16 #add, ; immediate			\ a b --
: ?dup  rax rax test, 8 #je, 0 [rbp] rax mov, rbp 8 #add, ; immediate	\ n -- n n | 0
: rot   rcx rax mov, rax -16 [rbp] mov, rdx -8 [rbp] mov,
        -16 [rbp] rdx mov, -8 [rbp] rcx mov, ; immediate		\ a b c -- b c a
: -rot  rcx rax mov, rax -8 [rbp] mov, rdx -16 [rbp] mov,
        -8 [rbp] rdx mov, -16 [rbp] rcx mov, ; immediate		\ a b c -- c a b
: tuck  rcx -8 [rbp] mov, -8 [rbp] rax mov, 0 [rbp] rcx mov, rbp 8 #add, ; immediate  \ a b -- b a b
: 2dup  rcx -8 [rbp] mov, 0 [rbp] rax mov, 8 [rbp] rcx mov, rbp 16 #add, ; immediate  \ a b -- a b a b

\ --- more arithmetic / logic ---
: 1+     rax inc, ; immediate						\ n -- n+1
: 1-     rax dec, ; immediate						\ n -- n-1
: 0=     rax rax test, sete, movzxb, rax neg, ; immediate		\ n -- flag
: invert rax not, ; immediate						\ n -- ~n (alias of not)
: cells  rax 3 #shl, ; immediate					\ n -- n*8
: cell+  rax 8 #add, ; immediate					\ a -- a+8
\ signed max/min: compare a(nos) - b(tos); keep b unless a wins, then rax = a
: max    rcx -8 [rbp] mov, rcx rax cmp, 3 #jle, rax rcx mov, rbp -8 #add, ; immediate  \ a b -- max
: min    rcx -8 [rbp] mov, rcx rax cmp, 3 #jge, rax rcx mov, rbp -8 #add, ; immediate  \ a b -- min

\ --- memory access (absolute address in tos; cf. @d/!d which are r13-relative) ---
: @   rax 0 [rax] mov, ; immediate					\ a -- n
: !   rcx -8 [rbp] mov, 0 [rax] rcx mov, rax -16 [rbp] mov, rbp -16 #add, ; immediate  \ n a --
: c@  rax 0 [rax] movb, movzxb, ; immediate				\ a -- c  (zero-extended)
: +!  rcx -8 [rbp] mov, 0 [rax] rcx add, rax -16 [rbp] mov, rbp -16 #add, ; immediate  \ n a --
\ erase ( a n -- ) : zero n bytes at a, via rep stosb (al=0)
: erase rdi -8 [rbp] mov, rcx rax mov, rax rax xor,
        cld, repe, stosb, rax -16 [rbp] mov, rbp -16 #add, ; immediate

\ /string ( a u n -- a+n u-n ) : advance a string by n (bump addr, shrink len)
: /string rcx rax mov, -16 [rbp] rcx add, rax -8 [rbp] mov, rax rcx sub, rbp -8 #add, ; immediate


