\ Host comparisons shared by the reusable typed GPU kernels.
\ Compare two address/length pairs exactly, using the standard double-cell stack shape.
: d= ( a0 a1 b0 b1 -- flag ) rot = -rot = and ;

\ Duplicate a three-cell argument tuple without changing its order.
: 3dup ( a b c -- a b c a b c ) 2 pick 2 pick 2 pick ;

\ Divide an unsigned two-cell numerator by one cell; the quotient must fit one cell.
def um/mod ( low high divisor -- remainder quotient )
    rcx rax mov, rdx -8 [rbp] mov, rax -16 [rbp] mov,
    rcx div, -16 [rbp] rdx mov, rbp -8 #add, ret,

\ Move one cell backward within a checked host array.
: cell- ( address -- previous ) cell - ;

\ Consume one callback argument at runtime rather than executing Firth's drop emitter.
: rdna-ignore-one ( value -- ) drop ;

\ Consume a pair of observer arguments through a callable native execution token.
: rdna-ignore-two ( first second -- ) 2drop ;

\ Return false through an ordinary callable word.
: rdna-false ( -- flag ) false ;

\ Return true through an ordinary callable word.
: rdna-true ( -- flag ) true ;

