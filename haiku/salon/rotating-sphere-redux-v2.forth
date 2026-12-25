: q dup * ;
: dst q swap q + sqrt ;
: acos dup q 1 - negate sqrt swap 1 + atan2 2 * ;

: r 0.5 ;
: ' 0.5 - ;
: l x ' y ' dst ;

: in? l r < ;
: z r q l q - sqrt ;

: th y ' acos 2 * pi / ;
: ph z x ' atan2 pi / t 10 / + ;

: txtr 25 25 z* cos >r cos r> < 0.3 max ;

ph th txtr
z *
in? *
dup dup
