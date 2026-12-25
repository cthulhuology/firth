: q dup * ;
: d2 q swap q + ;
: acos dup q .75 - negate sqrt swap .5 + atan2 4 * ;

: r 0.45 ;
: r2 r q ;
: tl 1.43 t sin 6 / + ;

: ' 0.5 - ;
: 's ' tl cos * ;
: 'c ' tl sin * ;
: x' x 'c y 's - ;
: y' y 'c x 's + ;
: l2 x ' y ' d2 ;

: in? l2 r2 < ;
: z r2 l2 - sqrt ;

: th y' acos 2.5 * pi / ;
: ph z x' atan2 pi / t 7 / + ;

: txtr 25 25 z* cos >r cos r> < ;

z in? * 1.75 *
ph th txtr
over dup
