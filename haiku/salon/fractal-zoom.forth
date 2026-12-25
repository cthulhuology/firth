: zoom 0 @ 1 + ;
: x x 1 @ + zoom * ;
: y y 2 @ + zoom * ;
: t 0 ;

zoom 5 !
0 @ dt 1 button * .1 * + 0 !
0 @ dt 0 button * -.1 * + 0 !

mx 1 @ + 5 @ * zoom / mx - 1 !
my 2 @ + 5 @ * zoom / my - 2 !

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
