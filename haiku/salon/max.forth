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

( : txtr 25 25 z* cos >r cos r> < 0.3 max ; )

: r@ r> dup >r ;
: j r> r> dup >r swap >r ;
: v * floor 3 mod 1 = ;
: l dup dup r@ v
swap j v and swap 3 * ;
: txtr >r >r 0 3 l l l l l drop + + + + + r> drop r> drop
;
ph th txtr
z *
in? *

: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 4 + sin swap
dup 3 * 5 + sin swap drop ;

t 15 / sin 6 * + rainbow 
