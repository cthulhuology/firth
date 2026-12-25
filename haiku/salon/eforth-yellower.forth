: ox x ;
: x 1 x - ;
: x x 2 pow x .05 * - 2 pow ;
y 7 pi * * pi - sin 0 max x pi * 2 * sin 0 max +
dup 0.8 * over 0.3 * dup 8 *
ox .5 - 3 pow y .5 - 3 pow + .12 / 1 swap - 16 * 0 max 1 min *
