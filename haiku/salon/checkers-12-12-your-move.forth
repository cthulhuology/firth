( Your move ! )
: board ( - f ) y 8 * floor x 8 * floor + 2 mod ;
: pwn ( c x y - c*f ) y 8 * - .5 - dup * swap x 8 * - .5 - dup * + 0.1 < or ;
: wp pwn ;
: bp pwn ;

: code ( brd wp bp - code ) 2 * + 2 * + ;
: digit ( x i - x.digit[i] ) 10 swap ** / floor 10 mod ;

: col ( x - x.digit[i] ) 10 r> dup >r ** / floor 10 mod 9 / ;

: xyi ( x y - x[t] y[t] ) t floor 5 mod rot over digit -rot digit ;

: ~ xyi wp ;

board

0
1 1 wp 3 1 wp 5 1 wp 7 1 wp
2 2 wp 4 2 wp 6 2 wp 8 2 wp
22111 44333 ~ 3 3 wp 5 3 wp
88887 44443 ~

0
2 8 bp 4 8 bp 6 8 bp 8 8 bp
1 7 bp 3 7 bp 5 7 bp 7 7 bp
12222 56666 ~
55544 55566 ~
6 6 bp 8 6 bp

code >r
00974 col
33042 col
90021 col
r> drop
