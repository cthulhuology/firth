: d dup ;
: px x t pi / d floor - 1.4 * 0.2 - ;
: r - d * + sqrt 0.018 < ;
px - d * y 0.5 - d * + sqrt 0.16 <
y 0.5 - px - atan2 abs t 10 * cos abs 0.8 * > *
px - d * y 0.58 r -
x x 8 * floor 0.5 + 8 / - d *
y 0.5 r
px > * +
d 0
