: n 6 ; ( n Columns ) : a 1 n / ;
: q a 2 * mod a > ;
x y 1.75 * + q    x y 1.75 * - q
2dup and -rot     x 2 * q push
not r@ and
swap not pop not and
