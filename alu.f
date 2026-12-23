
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
\ Duplicate the top data-stack cell.
: dup  0 [rbp] rax mov, rbp 8 #add, ; immediate				\ a -- a a

\ Discard the top data-stack cell.
: drop rax -8 [rbp] mov, rbp -8 #add, ; immediate			\ a --

\ Exchange the top two data-stack cells.
: swap rax -8 [rbp] xchg, ; immediate					\ a b -- b a

\ Copy the second data-stack cell to the top.
: over 0 [rbp] rax mov, rax -8 [rbp] mov, rbp 8 #add, ; immediate	\ a b -- a b a

\ --- return stack (rsp, grows down) ; keep >r / r> balanced before ; ---
\ Move the top data-stack cell to the return stack.
: >r  rax push, rax -8 [rbp] mov, rbp -8 #add, ; immediate		\ a --  (R: -- a)

\ Move the top return-stack cell to the data stack.
: r>  0 [rbp] rax mov, rax pop, rbp 8 #add, ; immediate			\ -- a  (R: a --)

\ Copy the top return-stack cell to the data stack.
: r@  0 [rbp] rax mov, rax 0 [rsp] mov, rbp 8 #add, ; immediate		\ -- a  (R: a -- a)

\ Push the current native return-stack pointer.
: @r  0 [rbp] rax mov, rax rsp mov, rbp 8 #add, ; immediate		\ -- rsp

\ --- arithmetic (signed; result in tos, nos nipped) ---
\ Add two cells.
: +  rax -8 [rbp] add, rbp -8 #add, ; immediate				\ a b -- a+b

\ Subtract the top cell from the second cell.
: -  rax -8 [rbp] sub, rax neg, rbp -8 #add, ; immediate		\ a b -- a-b

\ Multiply two signed cells.
: *  rcx -8 [rbp] mov, rcx imul, rbp -8 #add, ; immediate		\ a b -- a*b

\ Divide the second signed cell by the top cell.
: /  rcx rax mov, rax -8 [rbp] mov, cqo, rcx idiv, rbp -8 #add, ; immediate  \ a b -- a/b

\ --- logic ( & | ^ ~ in asm.f already alias these ) ---
\ Compute bitwise AND.
: and rax -8 [rbp] and, rbp -8 #add, ; immediate			\ a b -- a&b

\ Compute bitwise OR.
: or  rax -8 [rbp] or,  rbp -8 #add, ; immediate			\ a b -- a|b

\ Compute bitwise XOR.
: xor rax -8 [rbp] xor, rbp -8 #add, ; immediate			\ a b -- a^b

\ Invert all bits.
: not rax not, ; immediate						\ a -- ~a

\ --- shifts (count is tos) ; << >> are synonyms for lshift rshift ---
\ Shift a cell left by the supplied bit count.
: lshift rcx rax mov, rax -8 [rbp] mov, rax shl, rbp -8 #add, ; immediate  \ a n -- a<<n

\ Shift a cell right logically by the supplied bit count.
: rshift rcx rax mov, rax -8 [rbp] mov, rax shr, rbp -8 #add, ; immediate  \ a n -- a>>n

\ Shift a cell left by the supplied bit count.
: <<     rcx rax mov, rax -8 [rbp] mov, rax shl, rbp -8 #add, ; immediate  \ a n -- a<<n

\ Shift a cell right logically by the supplied bit count.
: >>     rcx rax mov, rax -8 [rbp] mov, rax shr, rbp -8 #add, ; immediate  \ a n -- a>>n

\ --- stores (value is nos, address is tos) ---
\ Store a byte at an absolute address.
: c!  rcx -8 [rbp] mov, 0 [rax] rcx movb, rax -16 [rbp] mov, rbp -16 #add, ; immediate  \ c a --

\ Store a 32-bit word at an absolute address.
: l!  rcx -8 [rbp] mov, 0 [rax] rcx movl, rax -16 [rbp] mov, rbp -16 #add, ; immediate  \ n a --

\ --- negate ---
\ Negate a signed cell.
: neg    rax neg, ; immediate						\ a -- -a

\ Negate a signed cell.
: negate rax neg, ; immediate						\ a -- -a  (alias)

\ --- comparisons (signed; leave -1 on true, 0 on false) ---
\ Test two cells for equality.
: =  -8 [rbp] rax cmp, sete,  movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag

\ Test two cells for inequality.
: <> -8 [rbp] rax cmp, setne, movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag

\ Test signed less-than.
: <  -8 [rbp] rax cmp, setl,  movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag

\ Test signed less-than-or-equal.
: <= -8 [rbp] rax cmp, setle, movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag

\ Test signed greater-than.
: >  -8 [rbp] rax cmp, setg,  movzxb, rax neg, rbp -8 #add, ; immediate	\ a b -- flag

\ Test signed greater-than-or-equal.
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
\ extended core vocabulary (also used by the optional FFI; see FIRTH.md)
\ ====================================================================
\ --- more stack words ---
\ Discard the second data-stack cell.
: nip   rbp -8 #add, ; immediate					\ a b -- b

\ Discard the top two data-stack cells.
: 2drop rax -16 [rbp] mov, rbp -16 #add, ; immediate			\ a b --

\ Duplicate the top cell when it is nonzero.
: ?dup  rax rax test, 8 #je, 0 [rbp] rax mov, rbp 8 #add, ; immediate	\ n -- n n | 0

\ Rotate three cells, moving the third cell to the top.
: rot   rcx rax mov, rax -16 [rbp] mov, rdx -8 [rbp] mov,
        -16 [rbp] rdx mov, -8 [rbp] rcx mov, ; immediate		\ a b c -- b c a

\ Rotate three cells, moving the top cell to third position.
: -rot  rcx rax mov, rax -8 [rbp] mov, rdx -16 [rbp] mov,
        -8 [rbp] rdx mov, -16 [rbp] rcx mov, ; immediate		\ a b c -- c a b

\ Copy the top cell beneath the second cell.
: tuck  rcx -8 [rbp] mov, -8 [rbp] rax mov, 0 [rbp] rcx mov, rbp 8 #add, ; immediate  \ a b -- b a b

\ Duplicate the top pair of data-stack cells.
: 2dup  rcx -8 [rbp] mov, 0 [rbp] rax mov, 8 [rbp] rcx mov, rbp 16 #add, ; immediate  \ a b -- a b a b

\ --- more arithmetic / logic ---
\ Increment a cell.
: 1+     rax inc, ; immediate						\ n -- n+1

\ Decrement a cell.
: 1-     rax dec, ; immediate						\ n -- n-1

\ Test a cell for zero.
: 0=     rax rax test, sete, movzxb, rax neg, ; immediate		\ n -- flag

\ Invert all bits.
: invert rax not, ; immediate						\ n -- ~n (alias of not)

\ Convert a cell count to a byte count.
: cells  rax 3 #shl, ; immediate					\ n -- n*8

\ Advance an address by one cell.
: cell+  rax 8 #add, ; immediate					\ a -- a+8

\ Keep the greater of two signed cells.
: max    rcx -8 [rbp] mov, rcx rax cmp, 3 #jle, rax rcx mov, rbp -8 #add, ; immediate  \ a b -- max

\ Keep the lesser of two signed cells.
: min    rcx -8 [rbp] mov, rcx rax cmp, 3 #jge, rax rcx mov, rbp -8 #add, ; immediate  \ a b -- min

\ --- memory access (absolute address in tos; cf. @d/!d which are r13-relative) ---
\ Fetch a cell from an absolute address.
: @   rax 0 [rax] mov, ; immediate					\ a -- n

\ Store a cell at an absolute address.
: !   rcx -8 [rbp] mov, 0 [rax] rcx mov, rax -16 [rbp] mov, rbp -16 #add, ; immediate  \ n a --

\ Fetch an unsigned byte from an absolute address.
: c@  rax 0 [rax] movb, movzxb, ; immediate				\ a -- c  (zero-extended)

\ Add a cell to the cell at an absolute address.
: +!  rcx -8 [rbp] mov, 0 [rax] rcx add, rax -16 [rbp] mov, rbp -16 #add, ; immediate  \ n a --

\ erase ( a n -- ) : zero n bytes at a, via rep stosb (al=0)
: erase rdi -8 [rbp] mov, rcx rax mov, rax rax xor,
        cld, repe, stosb, rax -16 [rbp] mov, rbp -16 #add, ; immediate

\ /string ( a u n -- a+n u-n ) : advance a string by n (bump addr, shrink len)
: /string rcx rax mov, -16 [rbp] rcx add, rax -8 [rbp] mov, rax rcx sub, rbp -8 #add, ; immediate

