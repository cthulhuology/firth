: q dup * ;
: d2 q swap q + ;
: acos dup q 1 - negate sqrt swap 1 + atan2 2 * ;

: r 0.5 ;
: r2 r q ;
: tl 1.58 t sin 5 / + ;

: ' 0.5 - ;
: 's ' tl cos * ;
: 'c ' tl sin * ;
: x' x 'c y 's - ;
: y' y 'c x 's + ;
: l2 x ' y ' d2 ;

: in? l2 r2 < ;
: z r2 l2 - sqrt ;

: th y' acos 2 * pi / ;
: ph z x' atan2 pi / t 9 / + ;

: txtr 25 25 z* cos >r cos r> < ;

z in? * 1.5 *
ph th txtr
over * dup rot

