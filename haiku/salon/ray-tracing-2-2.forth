( calculates a correct distance )
: x0 x 2 * 1 - ;
: y0 y 2 * 1 - ;
: d dup ;
: l
over -2 * over / 4 + >r
over x0 * over / >r
over y0 * over / 1 + d 1 -
d * r> d * + r> d * + sqrt 1 -
min
rot + swap
;
0
x0 d * y0 d * + 4 + sqrt
l l l l l l l l l l l l l l l l l l l l
drop
5 / d d
