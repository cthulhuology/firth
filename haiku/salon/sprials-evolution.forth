: square dup * ;
: dist square swap square + sqrt 0.05 * ;
: 2dup over over ;
: spiral
0.5 - swap 0.5 - 2dup dist
push t 10 / 1 mod sin 2 * * atan2 sin 0.5 * pop +
t * 10 / cos ;
x y spiral dup dup
