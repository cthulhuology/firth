: q 2 ** ;
0 0
3 push
: l
x .5 - r@ 3 + *
r@ 4 - t 1.9 / cos t 1.9 / sin z*
y .5 - r@ 1 + *
swap
t 6.8 / cos t 2.7 / sin z*
-rot
q swap q +
dup
8 *
swap
rot
q + 1.8 + q
-
abs .03 <
r@ /
pop .2 - push
max
;
: j l l l l ; j 
pop drop 
2.1 * dup 62 ** swap
