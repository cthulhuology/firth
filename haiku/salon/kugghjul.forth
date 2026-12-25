: r atan2 2 pi * / 12 * t r> * + 1 mod 0.5 > 0.03 * 0.2 + ;
: dist dup * swap dup * + sqrt ;
: gear 2dup 2dup dist -rot r < -rot dist 0.17 > * ;
: d 0.155 ;
: x x 0.5 - ; : y y 0.5 - ;
2 >r x d + y d + gear
0 -2 >r x d -  y d - gear
