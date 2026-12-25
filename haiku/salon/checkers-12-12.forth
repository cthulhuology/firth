( moved ... )
: board ( - f ) y 8 * floor x 8 * floor + 2 mod ;
: pwn ( c x y - c*f ) y 8 * - .5 - dup * swap x 8 * - .5 - dup * + 0.1 < or ;
: wp pwn ;
: bp pwn ;
board

0
1 1 wp 3 1 wp 5 1 wp 7 1 wp
2 2 wp 4 2 wp 6 2 wp 8 2 wp
2 4 wp 3 3 wp 5 3 wp 8 4 wp

0
2 8 bp 4 8 bp 6 8 bp 8 8 bp
1 7 bp 3 7 bp 5 7 bp 7 7 bp
2 6 bp 5 5 bp 6 6 bp 8 6 bp

: code ( brd wp bp - code ) 2 * + 2 * + ;
: col ( x - x.digit[i] ) 10 r> dup >r ** / floor 10 mod 9 / ;

code >r
00974 col
30042 col
90021 col
r> drop

( brd wp bp - r g b )
(
if wp return rgb_wp
if bp return rgb_bp
if brd re
turn rgb_w
return rgb_b
)
