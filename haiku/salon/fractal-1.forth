: x x .6 - 1 / ; : y y 0.15 - 1 / ;
: l
2dup
* 2 * .635 + -rot
dup * swap dup * - .04 t 5 / cos * +
;
: f l l l l l l l l l l l ;
y x f f f f
2dup dup 1 - * swap dup 1.5 t 3 / sin * - * + sqrt
-rot over sqrt + rot
