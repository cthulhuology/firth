: x x .5 - ;
: y y .5 - ;
: r ( x y - r ) 2dup negate z* + sqrt ;
: 2pi 6.2831 drop 1 ;
( z[r,t] = cos[2 pi r/L]*cos[2 pi t]*exp[-ct] )
: l .02 ;
: c .1 ;
: waves ( x y t - z )
>r
r 2pi * l.9 / cos
2pi r@ * cos *
c r> * negate exp *
;
( 1 x y r - 12 pow )

: waves2 ( x y t - z ) 
>r r 51 * r> 25 * - sin 1 + 2 / ;
: d1 t 7 * cos 40 / ;
: d2 t 5 * cos 40 / ;
: d3 t 3 * cos 60 / ;
x y d1 or t .23 and waves2
x d2 + y t .3 and waves2
x d3 < y d3 < t .2 * waves2
