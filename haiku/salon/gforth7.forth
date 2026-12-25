: sm x pi * sin * 1 min .6 * ;
: x x 0.5 + 1.7 / ;
: y y 0.4 + 1.7 / ;
: ox x 0.5 - ;
: oy y 0.6 - ;
: x x 0.3 - 11 * y * sin ;
: y y 1.1 - 7 * x * cos ;
: bb x ox - y oy - min * ;
x 21 * sin
y 23 * bb cos
x y * 11 * bb cos
x x * y y * + 1.1 -
ox ox * oy oy * + 0.08 swap - dup push 0 > * pop 35 * *
0 max 1 min
swap over * push
swap over * push
* pop pop
x + push y - pop
2dup bb z*
push push sm pop sm pop sm
