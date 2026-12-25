: hand push 
 dup 0 > swap pop <  * push dup 0.01 < swap 0.01 negate > * pop * ;
: n 2 * 1 - ;
: xn x n ; : yn y n ;
: h t 3600 / ceil 12 / pi * ;
: m t 3600 mod 60 / ceil 60 / pi * 2 * ;
: s t h 3600 * - m 60 * - 60 / pi 2 * * ;
: d dup dup dup >r >r >r >r
xn pop cos * yn pop sin * - xn pop sin * yn pop cos * + ;

: sc 
 dup 0.8 > swap 0.9 <  * push dup 0.015 < swap 0.015 negate > * pop * ;

: pi6 pi 6 / ;
: sc2 0 d sc
pi6 d sc +
pi6 2 * d sc +
pi6 3 * d sc +
pi6 4 * d sc +
pi6 5 * d sc +
pi6 6 * d sc +
pi6 7 * d sc +
pi6 8 * d sc +
pi6 9 * d sc +
pi6 10 * d sc +
pi6 11 * d sc + ;
s d 0.9 hand 
sc2
h d 0.5 hand
m d 0.8 hand + 
