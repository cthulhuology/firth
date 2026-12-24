
\ Native floating-point extension, compiled from source by an existing Firth.
\ Build with extended.f; this module is never interpreted by the bootstrap.
\ Values use x87 ST(0)-ST(7); memory and compiled constants use 64-bit doubles.
\ Decimal conversion and formatting resolve libc procedures in each process.
\ Mark the beginning of process-local floating conversion workspace.
here 'DATA @d - constant fmath-data-start

\ --- fp stack ---
\ Duplicate the top floating-point value.
: fdup   0 fld-st,  ; immediate			\ ( F: r -- r r )      fld st(0)

\ Copy the second floating-point value to the top.
: fover  1 fld-st,  ; immediate			\ ( F: a b -- a b a )  fld st(1)

\ Discard the top floating-point value.
: fdrop  0 fstp-st, ; immediate			\ ( F: r -- )          fstp st(0)

\ Discard the second floating-point value.
: fnip   1 fstp-st, ; immediate			\ ( F: a b -- b )      fstp st(1)

\ Exchange the top two floating-point values.
: fswap  1 fxch,    ; immediate			\ ( F: a b -- b a )    fxch st(1)

\ Discard the top two floating-point values.
: f2drop 0 fstp-st, 0 fstp-st, ; immediate	\ ( F: a b -- )

\ Duplicate the top pair of floating-point values.
: f2dup  1 fld-st, 1 fld-st, ; immediate	\ ( F: a b -- a b a b )

\ --- arithmetic ---
\ Add two floating-point values.
: f+  faddp, ; immediate				\ ( F: a b -- a+b )

\ Subtract the top floating-point value from the second value.
: f-  fsubp, ; immediate				\ ( F: a b -- a-b )

\ Multiply two floating-point values.
: f*  fmulp, ; immediate				\ ( F: a b -- a*b )

\ Divide the second floating-point value by the top value.
: f/  fdivp, ; immediate				\ ( F: a b -- a/b )

\ Double a floating-point value.
: f2* faddst, ; immediate				\ ( F: r -- r+r )

\ Take the reciprocal of a floating-point value.
: 1/f fld1, fdivrp, ; immediate			\ ( F: r -- 1/r )

\ Take the square root of a floating-point value.
: fsqrt   fsqrt, ; immediate

\ Take the absolute value of a floating-point value.
: fabs    fabs,  ; immediate

\ Negate a floating-point value.
: fnegate fchs,  ; immediate

\ --- constants ---
\ Push the x87 constant pi.
: pi       fldpi,  ; immediate			\ ( F: -- pi )

\ Push the x87 constant ln(2).
: ln2      fldln2, ; immediate

\ Push the x87 constant log2(e).
: log2(e)  fldl2e, ; immediate

\ Push the x87 constant log2(10).
: log2(10) fldl2t, ; immediate

\ Push the x87 constant log10(2).
: log10(2) fldlg2, ; immediate

\ Push floating-point zero.
: #0.0e    fldz,   ; immediate

\ Push floating-point one.
: #1.0e    fld1,   ; immediate

\ Push floating-point negative one.
: #-1.0e   fld1, fchs, ; immediate

\ --- load / store ; the address is the data-stack tos (rax) ---
\ Fetch a double-precision value onto the floating-point stack.
: f@  0 [rax] fld-d,  rax -8 [rbp] mov, rbp -8 #add, ; immediate	\ ( a -- )(F: -- r)

\ Store a double-precision value from the floating-point stack.
: f!  0 [rax] fstp-d, rax -8 [rbp] mov, rbp -8 #add, ; immediate	\ ( a -- )(F: r -- )

\ Fetch a double-precision value onto the floating-point stack.
: df@ 0 [rax] fld-d,  rax -8 [rbp] mov, rbp -8 #add, ; immediate

\ Store a double-precision value from the floating-point stack.
: df! 0 [rax] fstp-d, rax -8 [rbp] mov, rbp -8 #add, ; immediate

\ Fetch a single-precision value onto the floating-point stack.
: sf@ 0 [rax] fld-s,  rax -8 [rbp] mov, rbp -8 #add, ; immediate

\ Store a single-precision value from the floating-point stack.
: sf! 0 [rax] fstp-s, rax -8 [rbp] mov, rbp -8 #add, ; immediate

\ --- integer <-> float (via the free data-stack cell at [rbp]) ---
\ Convert a signed cell to a floating-point value.
: s>f 0 [rbp] rax mov, 0 [rbp] fild-d, rax -8 [rbp] mov, rbp -8 #add, ; immediate  \ ( n -- )(F: -- r)

\ Convert toward zero, preserving the caller's floating rounding mode.
: f>s
    0 [rbp] rax mov, rbp 8 #add,
    0 [rbp] fstcw, rcx 0 [rbp] mov, rdx rcx mov, rdx $c00 #or,
    0 [rbp] rdx mov, 0 [rbp] fldcw,
    0 [rbp] fistp-d, rax 0 [rbp] mov,
    0 [rbp] rcx mov, 0 [rbp] fldcw, ; immediate

\ --- fp rotate ---
\ Rotate the top three floating-point values.
: frot 1 fxch, 2 fxch, ; immediate			\ ( F: a b c -- b c a )

\ --- classify / compare : pack status C3:C0 to bits 6,2,1,0 ---
\ x = (status >> 8) & $47 :  C0->bit0  C1->bit1  C2->bit2  C3->bit6
: (fxam)  ( -- x )( F: r -- r )
    fxam,   0 [rbp] rax mov, rbp 8 #add, fstsw-ax, rax 8 #shr, rax $47 #and, ; immediate

\ Compare a floating-point value with zero and return status bits.
: (fcmpz) ( -- x )( F: r -- )
    ftst,   0 [rbp] rax mov, rbp 8 #add, fstsw-ax, rax 8 #shr, rax $47 #and,
    0 fstp-st, ; immediate

\ Compare two floating-point values and return status bits.
: (fcmp2) ( -- x )( F: r1 r2 -- )
    fcompp, 0 [rbp] rax mov, rbp 8 #add, fstsw-ax, rax 8 #shr, rax $47 #and, ; immediate

\ Test a floating-point value for equality with zero.
: f0= (fcmpz) $40 = ; 					\ ( -- flag )( F: r -- )

\ Test whether a floating-point value is less than zero.
: f0< (fcmpz) 1 = ;

\ Test whether a floating-point value is greater than zero.
: f0> (fcmpz) 0 = ;

\ Test two floating-point values for equality.
: f=  (fcmp2) $40 = ; 					\ ( -- flag )( F: r1 r2 -- )

\ Test two floating-point values for inequality.
: f<> (fcmp2) $40 <> ;

\ Test floating-point greater-than.
: f>  (fcmp2) 1 = ;

\ Test floating-point less-than.
: f<  (fcmp2) 0 = ;

\ Test floating-point greater-than-or-equal.
: f>= (fcmp2) dup 1 = swap $40 = or ;

\ Test floating-point less-than-or-equal.
: f<= (fcmp2) dup 0 = swap $40 = or ;

\ Classify a floating-point value as NaN without consuming it.
: ?nan   (fxam) $45 and 1 = ; 				\ ( -- flag )( F: r -- r )

\ Classify a floating-point value as either infinity.
: ?inf   (fxam) $45 and 5 = ;

\ Classify a floating-point value as positive infinity.
: ?infp  (fxam) $47 and 5 = ;

\ Classify a floating-point value as negative infinity.
: ?infm  (fxam) $47 and 7 = ;

\ Classify a floating-point value as either signed zero.
: ?zero  (fxam) $45 and $40 = ;

\ Classify a floating-point value as positive zero.
: ?zerop (fxam) $47 and $40 = ;

\ Classify a floating-point value as negative zero.
: ?zerom (fxam) $47 and $42 = ;

\ Test the sign bit of a floating-point value.
: ?neg   (fxam) 2 and 0 <> ;

\ --- rounding : set the FPU RC bits, round to integer, restore ---
\ Round a floating-point value using the current x87 mode.
: [fround] frndint, ; immediate				\ ( F: r -- r' ) current mode

\ (rounding) ( rc -- )( F: r -- r' ) : rc = RC bits (0 / $400 / $800 / $c00)
def (rounding)
    rcx rax mov, rax -8 [rbp] mov, rbp -8 #add,		\ rc -> rcx, drop it
    0 [rbp] fstcw, rdx 0 [rbp] mov,			\ save control word (rdx = orig)
    r10 rdx mov, r10 $fffff3ff #and, r10 rcx or,	\ clear RC bits, set new
    0 [rbp] r10 mov, 0 [rbp] fldcw,			\ load modified control word
    frndint,						\ round ST(0)
    0 [rbp] rdx mov, 0 [rbp] fldcw,			\ restore control word
    ret,

\ Round a floating-point value to the nearest integer.
: fround   0    (rounding) ; 				\ ( F: r -- r' ) to nearest

\ Round a floating-point value toward negative infinity.
: floor    $400 (rounding) ; 				\ toward -inf

\ Round a floating-point value toward positive infinity.
: froundup $800 (rounding) ; 				\ toward +inf

\ Round a floating-point value toward zero.
: ftrunc   $c00 (rounding) ; 				\ toward zero


\ Keep the strtod procedure address process-local and resolve it on first use.
0 value strtod-proc

\ Keep the snprintf procedure address process-local and resolve it on first use.
0 value snprintf-proc

\ Reserve a bounded NUL-terminated floating input buffer.
create float-input 258 allot

\ Reserve strtod's end-pointer cell.
variable float-end

\ Reserve floating literal bits without keeping initialized data in the image.
variable float-bits

\ Reserve a formatting buffer for round-trippable double output.
create float-output 128 allot

\ Resolve a required libc symbol and diagnose missing runtime support.
: float-procedure ( a n -- address )
    0 -rot find-symbol dup 0= if s" missing floating libc procedure" cli-fail then ;

\ Call strtod while retaining the caller's complete x87 stack.
def (strtod) ( z end-pointer function -- )
    r11 rax mov, rdi -16 [rbp] mov, rsi -8 [rbp] mov,
    r10 rsp mov, rsp -16 #and, rsp 128 #sub, 0 [rsp] r10 mov,
    16 [rsp] fnsave, 16 [rsp] fldcw,
    r11 call,
    16 [rsp] frstor, rsp 0 [rsp] mov,
    0 [rbp] xmm0 movsd, 0 [rbp] fld-d,
    rax -24 [rbp] mov, rbp -24 #add, ret,

\ Parse a complete counted floating value; failure leaves the float stack alone.
: >float ( a n -- flag )
    dup 0 < over 256 > or if 2drop 0 exit then
    dup 0= if 2drop #0.0e -1 exit then
    dup >r float-input swap copy-bytes
    0 r@ 0 do float-input i + c@ 32 > or loop
    0= if r> drop #0.0e -1 exit then
    float-input c@ 32 <= if r> drop 0 exit then
    r@ 0 do
        float-input i + c@ $df and [char] D = if
            [char] e float-input i + c!
        then
    loop
    float-input r@ + 1- c@ $df and [char] E = if
        [char] 0 float-input r@ + c! r> 1+ >r
    then
    0 float-input r@ + c!
    strtod-proc 0= if s" strtod" float-procedure to strtod-proc then
    float-input float-end strtod-proc (strtod)
    float-end @ float-input r> + = if -1 else fdrop 0 then ;

\ Emit a double literal through a free data-stack cell without changing TOS.
: float-literal,
    float-bits f! rcx float-bits @ #mov,
    0 [rbp] rcx mov, 0 [rbp] fld-d, ;

\ Compile a floating value from the floating stack into the current context.
: fliteral float-literal, ; immediate

\ Define a constant that pushes a double without storing a process address.
def fconstant
    offset ] #call, offset entry, #call,
    offset float-literal, #call,
    offset ret, #call, offset [ #call, ret,
immediate

\ Round an address up to a double's eight-byte alignment.
: faligned 7 + -8 and ;

\ Align the data frontier before allocating floating storage.
: falign here dup faligned swap - allot ;

\ Convert a floating-element count to a byte count.
: floats 8 * ;

\ Advance an address by one double.
: float+ 8 + ;

\ Define aligned zero-initialized storage for one double.
def fvariable
    offset ] #call, offset falign #call, offset variable #jmp,
immediate

\ Save the integer dispatcher before installing the extension's numeric hook.
: integer-number, number, ;

\ Recognize decimal floating syntax without stealing hexadecimal integer input.
: float-token? ( a n -- flag )
    over c@ [char] $ = if 2drop 0 exit then
    0 -rot 0 do
        dup i + c@ dup [char] . = swap $df and dup [char] E = swap [char] D = or or
        rot or swap
    loop drop ;

\ Parse and compile decimal floating tokens, otherwise retain integer dispatch.
: number,
    dup 0= #IN @d 0 > and if
        'TIB @d IN> @d + #IN @d 2dup float-token? if
            >float if drop float-literal, -1 exit then
        else 2drop then
    then integer-number, ;

\ Activate the extension hook after its definition has been completed.
['] number, >NUMBER, !d

\ Format the top floating value using libc, retaining all lower float values.
def (float-format) ( buffer length function -- length )
    r11 rax mov, rdi -16 [rbp] mov, rsi -8 [rbp] mov,
    0 [rbp] fstp-d, xmm0 0 [rbp] movsd,
    r10 $206737312e25 #mov, 16 [rbp] r10 mov, rdx 16 [rbp] lea,
    r10 rsp mov, rsp -16 #and, rsp 128 #sub, 0 [rsp] r10 mov,
    16 [rsp] fnsave, 16 [rsp] fldcw,
    rax 1 #mov, r11 call,
    16 [rsp] frstor, rsp 0 [rsp] mov,
    rbp -16 #add, ret,

\ Print a double with seventeen significant digits and a trailing space.
: f.
    snprintf-proc 0= if s" snprintf" float-procedure to snprintf-proc then
    float-output 128 snprintf-proc (float-format)
    dup 0 >= over 128 < and require float-output swap type ;

\ Report the number of occupied x87 registers without disturbing their values.
def fdepth
    0 [rbp] fnstenv, 0 [rbp] fldenv,
    rdx 8 [rbp] mov, r8 8 #mov, rcx rcx xor,
    'c
    r9 rdx mov, r9 3 #and, r9 3 #cmp, 3 #je, rcx inc,
    rdx 2 #shr, r8 dec, 'c 6 + - #jnz,
    0 [rbp] rax mov, rbp 8 #add, rax rcx mov, ret,

\ Empty the x87 stack and restore the default floating environment.
: fclear fninit, ; immediate

\ Floating conversion caches and work buffers must be fresh in a saved process.
fmath-data-start >dfa here over - volatile
