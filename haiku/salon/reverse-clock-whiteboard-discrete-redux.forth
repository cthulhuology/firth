: n 2 * 1 - ;
: xn x n ; : yn y n ;
: h t 3600 / 12 / pi * 2 * negate ;
: m t 3600 mod 60 / ceil 60 / pi * 2 * negate ;
: s t 60 mod floor 60 / pi * 2 * negate ;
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
: hhand h d
 dup 0 > swap 0.3 <  * push dup 0.03 < swap -0.03 > * pop * ;
: mhand m d
 dup 0 > swap 0.6 <  * push dup 0.02 < swap -0.02 > * pop * ;
: c 0 0.01398413 + sin pi -1.2132423 + sin ;
: iterate 2dup z* c z+ ;
: norm dup * swap dup * + ;
: j 2dup >r >r norm 4 > + r> r> iterate ;
: shand s d
 dup 0 > swap 0.8 < * push dup 0.01 < swap -0.01 > * floor pop * ;
shand 
mhand 
hhand sc2 +
j j j j j j j j j j j drop drop 4.5 mod dup dup
