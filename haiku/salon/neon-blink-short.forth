: ' 8 * 4 - 2 mod 1 -  3 * abs ;
: d dup ;
: j + 1 mod  6 * 3 - abs 1 - r> * rot ;
.05
x ' y ' + 1 -
t 9 + * .3 * sin abs
/
d d >r >r >r
t 9 + 10 / 1 mod d d
1 j
2 3 / j
1 3 / j
