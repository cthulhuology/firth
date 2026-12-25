: o over ;
: d dup ;
: 1m swap ;
: 2m >r 1m r> 1m ;

: len d * 1m d * + sqrt ;
: x' x 0.5 - y 0.5 - t sin * 1m t cos * + ;
: y' x 0.5 - y 0.5 - t cos * 1m t sin * - ;
: r1 12 / cos 2 / ;
: r2 2 pi * + 12 / cos 2 / ;
: r3 4 pi * + 12 / cos 2 / ;
: colour 8 pi * / ; 

y' x' atan2 pi + d d d r3 1m r2 2m r1 
x' y' len d d >r >r > 1m r> > 2m r> > + + 2 pi * * + colour
x' y' len 1 1m - *

: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;
1.5 + rainbow
