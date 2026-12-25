: x x x y t .1 * + + sin + 2.1 * ;
: y y x t .07 * + cos + 3 * ;
: harm ( a b c d x - a+b*sin[x*d+c] ) * + sin * + ;
: xy
y .5 - pi * tan
x .5 - pi * tan
;

: r xy dup * swap dup * + sqrt 2 / ;
: a y .5 - x .5 - atan2 ;

0
1 3 t 2 / + 8 t r + harm
.7 2 t 3 * + 3 t 4 / a + harm
.5 3 t 7 * + 17 t r + harm
.7 6 t 11 * + 12 t 13 / a + harm
5 / .5 + r - abs 0.01 - 1 - negate abs dup 4 ** swap 20 **
