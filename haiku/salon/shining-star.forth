: x x .5 - ;
: y y .5 - ; : X .5 - ;
: r ( x y - r ) 2dup z* + sqrt ;
( z[r,t] = cos[2 pi r/L]*cos[2 pi t]*exp[-ct] )
: l .02 ;
: c .1 ;
: waves ( x y t - z )
>r
r l.9 / cos
r@ cos *
c r> * negate exp *
;
( 1 x y r - 12 pow )

: waves2 ( x y t - z ) 
>r r 51 * r> 25 * - sin 1 + 2 / ;
: d1 t 1 and cos 10 / ;
: d2 t 2 and cos 20 / ;
: d3 t 3 and cos 30 / ;
x y d1 or t .23 and waves2
x d2 + y t .3 * waves2
x d3 < y d3 < t .2 and waves2
