( Make harmonique )
: harm ( a b c d x - a+b*sin[x*d+c] ) * + sin * + ;

: r y .5 - dup * x .5 - dup * + sqrt ;
: a y .5 - x .5 - atan2 ;

( Fourier Series )
0
1 3 t 2 / + 8 t r + harm
.7 2 t 3 * + 3 t 4 / r + harm
.5 3 t 7 * + 17 t x + harm
.8 6 t 11 * + 15 t 13 / r + harm
5 / .5 + a - abs 0.01 - 1 - negate abs dup 4 ** swap 20 **
