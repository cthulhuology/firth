
\ fmath.f
\
\ Optional x87 floating point, modeled on SwiftForth. The float values
\ live on the FPU register stack ST(0)-ST(7) -- a third stack, separate from the
\ data stack (rbp) and return stack (rsp).  the icode words below are immediate
\ compiling words that inline x87 instructions; higher-level words layer on top.
\ f@/f! are treated as 64-bit double (df) here.
\
\ This package is outside the normal image and oracle. See FIRTH.md for its
\ current scope and remaining floating literal/defining-word work.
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

\ Convert a floating-point value to a signed cell.
: f>s 0 [rbp] rax mov, rbp 8 #add, 0 [rbp] fistp-d, rax 0 [rbp] mov, ; immediate   \ ( -- n )(F: r -- )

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

