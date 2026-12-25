( Precision Binary Timer )
: width 64 ;
: =? width * floor = ;
: bit 2 swap ** / floor 2 mod ;
: & ( f t n - f or [t.bit[n] and [x==n]] ) swap 1024 * swap dup 1 x - =? -rot bit and or ;
 
0
t 0 & t 1 & t 2 & t 3 & t 4 & t 5 & t 6 & t 7 & t 8 & t 9 &
0
t 10 & t 11 & t 12 & t 13 & t 14 & t 15 & t 16 & t 17 & t 18 & t 19 &
0
t 20 & t 21 & t 22 & t 23 & t 24 & t 25 & t 26 & t 27 & t 28 & t 29 &
