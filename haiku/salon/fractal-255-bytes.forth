: l
2dup
* 2 * .63 +
-rot
dup * swap dup * - .04 t 5 / cos * +
;
: f l l l l l l l l l l ;
y .15 -
x .6 -
f f f f
( colours )
2dup dup 1 t 9 / sin * - * swap dup 1.5 t 3 / sin * - * + sqrt
-rot over sqrt + rot
0 max
x .5 - dup * y .5 - dup * + sqrt +
-rot
