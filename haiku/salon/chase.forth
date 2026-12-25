: +! dup @ rot + swap ! ;
mx 0 @ > if .3 dt * 0 +! then
mx 0 @ < if -.3 dt * 0 +! then
my 1 @ > if .3 dt * 1 +! then
my 1 @ < if -.3 dt * 1 +! then
0 @ x - dup *
1 @ y - dup * + .01 <
0 @ x - 1 @ y - atan2 2 / .5 + over * 2dup + x *
x 0 @ - + swap
y 1 @ - + rot
x y * 0 @ 1 @ * - +
