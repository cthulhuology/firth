( Show digits ... )
( WARNING: Shader text limit )
: width 16 ;
: 2r@ r> r> 2dup >r >r ;
: bit ( v n - v.bit[n] ) 2 swap ** / floor 2 mod ;
: xy? ( x1 y1 - f ) y width * floor = swap x width * floor = and ;
: show ( ch x1 y1 - f ) >r >r
0 swap ( f ch | x1 y1 )
2812 over bit 2r@ 0 2 z+ xy? * rot + swap ( bit*f[xy?]+f ch )
7051 over bit 2r@ 1 2 z+ xy? * rot + swap
2996 over bit 2r@ 2 2 z+ xy? * rot + swap
2917 over bit 2r@ 0 1 z+ xy? * rot + swap
2906 over bit 2r@ 1 1 z+ xy? * rot + swap
3061 over bit 2r@ 2 1 z+ xy? * rot + swap
2380 over bit 2r@ 0 0 z+ xy? * rot + swap
6635 over bit 2r@ 1 0 z+ xy? * rot + swap
2644 over bit 2r@ 2 0 z+ xy? * rot + 0 <>
swap drop r> r> drop drop
;

: ss t floor 60 mod ;
: mm t 60 / floor 60 mod ;

: indicator dup >r 10 mod 9 6 show
r> 10 / floor 10 mod 3 6 show or
t 2 * floor 2 mod 12 6 6 show * or ;

0 ss indicator
x width * floor 4 xy?
( x width * floor 10 xy? or )
