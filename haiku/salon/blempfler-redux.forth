: x x 2 * 1 - ;
: y y 2 * 1 - ;
y x atan2 pi / 3 *
x x * y y * + 6 * cos 6 / +
dup .5 -
: x x negate ;
: y y negate ;
y x t sin * atan2 pi / 3 *
x x * y y * + 6 * cos 6 / +
dup .5 +
push + pop
