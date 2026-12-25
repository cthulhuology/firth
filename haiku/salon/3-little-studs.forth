.04

: a * dup cos swap sin z* y ;
: b sin .5 * abs - .18 - + dup * swap x ;
: c / 1 mod 2 * 1 - dup 0 > 2 * 1 - * ;

: cir0 t -2.3 a .6 / t b .6 / t 9.1 c 1.5 * - .1 - + dup * + sqrt - 0 max .25 ** ;

.2 0 0 cir0
.055 .075 .075 cir0 -
.055 -.075 .075 cir0 -
.055 .075 -.075 cir0 -
.055 -.075 -.075 cir0 -
4 /
max

: cir1 t 1.7 a .8 / t b .8 / t 11 c - .15 - + dup * + sqrt - 0 max .2 ** ;

.2 0 0 cir1
.055 .075 .075 cir1 -
.055 -.075 .075 cir1 -
.055 .075 -.075 cir1 -
.055 -.075 -.075 cir1 -
2 /
max

: cir2
t -2 a
t .8 * b
t 7 / 1 mod 1.4 * .7 - dup 0 > 2 * 1 - * - .15 - + dup * + sqrt - 0 max .15 ** ;

.2 0 0 cir2
.055 .075 .075 cir2 -
.055 -.075 .075 cir2 -
.055 .075 -.075 cir2 -
.055 -.075 -.075 cir2 -
max
.9 *

dup sqrt 0 -rot
