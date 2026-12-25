: x x 0.5 - ;
: y y 0.5 - ;
: dist ( x y -- n ) y - dup * swap x - dup * + sqrt ;
0 -0.3 dist 0.7 <
0 -0.3 dist 0.65 > and 0.3 * 
x 6 * y 11 * * x 5 * y t 5 mod + x 2dup z* + + dist 0.1 *
0 -0.3 dist 0.65 < *
