: sqr dup * ;
: dst sqr swap sqr + sqrt ;
: acos dup sqr 1 - negate sqrt swap 1 + atan2 2 * ;

: rad 0.5 ;

: x' x 0.5 - ;
: y' y 0.5 - ;
: len x' y' dst ;

: inside? len rad < ;
: z rad sqr len sqr - sqrt ;

: theta y' acos 2 * pi / ;
: phi z x' atan2 pi / t 10 / + ;

: txtr ( fi th - k ) dup 3 * t + sin 25 *
sin sqrt sqrt + swap 15 * cos 7 + * ;

phi theta txtr
z *
inside? *

: rainbow ( .f - r g b )
1.57 +
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

rainbow
