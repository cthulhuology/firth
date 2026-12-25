( Make harmonique )
: q dup * ;
: n 1 + 2 / ;
: y' x .5 - q y .5 - q + sqrt ;
: x' y' sin n negate 3 * ;

: harm ( a b c d x - a+b*sin[x*d+c] ) * + sin * + ;

( Fourier Series )
0
1 3 t 2 / + 8 t x' + harm
.7 2 t 3 * + 3 t 4 / x' + harm
.5 3 t 7 * + 17 t x' + harm
.7 6 t 11 * + 13 t 13 / x' + harm
5 / .5 + x .5 - q y .5 - q + sqrt - abs 0.01 - 1 - negate abs dup 4 ** swap 20 **
