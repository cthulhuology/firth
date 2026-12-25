: n 1 + 2 / ;
: x x .5 - t cos n + ;
: y y .5 - t cos n + ;
: poly
( x - sum[ai*x^i], i=0..n )
( a0 a1 a2 a3 x - poly[x] )
( a3x3 a2x2 a1x a0 =
[[a3x a2]x a1]x a0 )
push r@ * + r@ * + r@ * + pop drop ;

-1 5 -3 4 t sin x atan2 y * 14 * cos poly cos n
6 5 2 -7 y x sin atan2 t * cos 6 * poly cos n
5 -3 -8 3 y x sin atan2 cos poly cos n
