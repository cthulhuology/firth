: x x .4 - 2 / ; : y y 0.1 + 2 / ;
: l
2dup
* 2 * .63 + cos -rot
dup * swap dup * - .09 sin +
;
: f l l l l l l l l l ;
0
y x f f f f f
abs swap 9 ** 3 /
