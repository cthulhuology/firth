: xt dup 0.9 < swap 0.1 > * ;
: yt dup 0.6 < swap 0.4 > * ;
: r yt swap xt * ;
: y' y  t 2 *  1 x - log + cos
.1 * +
0.1 +
t 2 * cos .1 * negate + ;
: x' x y cos .1 * + 0.07 - ;
x' y' 0.2 - r
x' y' 0.2 - r
x' y' r




