: square ( n -- n ) dup * ;
: d ( x y -- d ) y - square swap x - square + sqrt ;
0.5 0.5 d 0.3 <
x 0.5 - abs 0.3 < y 0.5 < * or
0.4 0.6 d 0.05 > and
0.6 0.6 d 0.05 > and
x pi * 12 * cos 0.05 * 0.15 + y < and
dup dup
( make spooky )
x t + 11 * cos y 17 * + sin 0.5 * +
