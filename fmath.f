\ fmath.f
\
\ x87 floating point, after the SwiftForth set in math.txt.  the float values
\ live on the FPU register stack ST(0)-ST(7) -- a third stack, separate from the
\ data stack (rbp) and return stack (rsp).  the icode words below are immediate
\ compiling words that inline x87 instructions; higher-level words layer on top.
\ f@/f! are treated as 64-bit double (df) here.
\
\ todo (compare / round / literal): frot, [fround], (fxam) (fcmpz) (fcmp2) and
\ the f0= f< f= ... built on them -- they need fxam,/ftst,/fcompp,/fstsw and the
\ status-word bit extraction; coming next.

\ --- fp stack ---
: fdup   0 fld-st,  ; immediate			\ ( F: r -- r r )      fld st(0)
: fover  1 fld-st,  ; immediate			\ ( F: a b -- a b a )  fld st(1)
: fdrop  0 fstp-st, ; immediate			\ ( F: r -- )          fstp st(0)
: fnip   1 fstp-st, ; immediate			\ ( F: a b -- b )      fstp st(1)
: fswap  1 fxch,    ; immediate			\ ( F: a b -- b a )    fxch st(1)
: f2drop 0 fstp-st, 0 fstp-st, ; immediate	\ ( F: a b -- )
: f2dup  1 fld-st, 1 fld-st, ; immediate	\ ( F: a b -- a b a b )

\ --- arithmetic ---
: f+  faddp, ; immediate				\ ( F: a b -- a+b )
: f-  fsubp, ; immediate				\ ( F: a b -- a-b )
: f*  fmulp, ; immediate				\ ( F: a b -- a*b )
: f/  fdivp, ; immediate				\ ( F: a b -- a/b )
: f2* faddst, ; immediate				\ ( F: r -- r+r )
: 1/f fld1, fdivrp, ; immediate			\ ( F: r -- 1/r )
: fsqrt   fsqrt, ; immediate
: fabs    fabs,  ; immediate
: fnegate fchs,  ; immediate

\ --- constants ---
: pi       fldpi,  ; immediate			\ ( F: -- pi )
: ln2      fldln2, ; immediate
: log2(e)  fldl2e, ; immediate
: log2(10) fldl2t, ; immediate
: log10(2) fldlg2, ; immediate
: #0.0e    fldz,   ; immediate
: #1.0e    fld1,   ; immediate
: #-1.0e   fld1, fchs, ; immediate

\ --- load / store ; the address is the data-stack tos (rax) ---
: f@  0 [rax] fld-d,  rax -8 [rbp] mov, rbp -8 #add, ; immediate	\ ( a -- )(F: -- r)
: f!  0 [rax] fstp-d, rax -8 [rbp] mov, rbp -8 #add, ; immediate	\ ( a -- )(F: r -- )
: df@ 0 [rax] fld-d,  rax -8 [rbp] mov, rbp -8 #add, ; immediate
: df! 0 [rax] fstp-d, rax -8 [rbp] mov, rbp -8 #add, ; immediate
: sf@ 0 [rax] fld-s,  rax -8 [rbp] mov, rbp -8 #add, ; immediate
: sf! 0 [rax] fstp-s, rax -8 [rbp] mov, rbp -8 #add, ; immediate

\ --- integer <-> float (via the free data-stack cell at [rbp]) ---
: s>f 0 [rbp] rax mov, 0 [rbp] fild-d, rax -8 [rbp] mov, rbp -8 #add, ; immediate  \ ( n -- )(F: -- r)
: f>s 0 [rbp] rax mov, rbp 8 #add, 0 [rbp] fistp-d, rax 0 [rbp] mov, ; immediate   \ ( -- n )(F: r -- )

\ --- fp rotate ---
: frot 1 fxch, 2 fxch, ; immediate			\ ( F: a b c -- b c a )

\ --- classify / compare : pack status C3:C0 to bits 6,2,1,0 ---
\ x = (status >> 8) & $47 :  C0->bit0  C1->bit1  C2->bit2  C3->bit6
: (fxam)  ( -- x )( F: r -- r )
    fxam,   0 [rbp] rax mov, rbp 8 #add, fstsw-ax, rax 8 #shr, rax $47 #and, ; immediate
: (fcmpz) ( -- x )( F: r -- )
    ftst,   0 [rbp] rax mov, rbp 8 #add, fstsw-ax, rax 8 #shr, rax $47 #and,
    0 fstp-st, ; immediate
: (fcmp2) ( -- x )( F: r1 r2 -- )
    fcompp, 0 [rbp] rax mov, rbp 8 #add, fstsw-ax, rax 8 #shr, rax $47 #and, ; immediate

: f0= (fcmpz) $40 = ;					\ ( -- flag )( F: r -- )
: f0< (fcmpz) 1 = ;
: f0> (fcmpz) 0 = ;
: f=  (fcmp2) $40 = ;					\ ( -- flag )( F: r1 r2 -- )
: f<> (fcmp2) $40 <> ;
: f>  (fcmp2) 1 = ;
: f<  (fcmp2) 0 = ;
: f>= (fcmp2) dup 1 = swap $40 = or ;
: f<= (fcmp2) dup 0 = swap $40 = or ;

: ?nan   (fxam) $45 and 1 = ;				\ ( -- flag )( F: r -- r )
: ?inf   (fxam) $45 and 5 = ;
: ?infp  (fxam) $47 and 5 = ;
: ?infm  (fxam) $47 and 7 = ;
: ?zero  (fxam) $45 and $40 = ;
: ?zerop (fxam) $47 and $40 = ;
: ?zerom (fxam) $47 and $42 = ;
: ?neg   (fxam) 2 and 0 <> ;

\ --- rounding : set the FPU RC bits, round to integer, restore ---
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
: fround   0    (rounding) ;				\ ( F: r -- r' ) to nearest
: floor    $400 (rounding) ;				\ toward -inf
: froundup $800 (rounding) ;				\ toward +inf
: ftrunc   $c00 (rounding) ;				\ toward zero
