: 5pi 6 pi * ;
: d dup * swap dup * + sqrt
  t 2pi / sin 5 / +
;
: s push - swap pop - 2dup d
push atan2 0.06 * r@ +
200 * sin 1 pop - * ;
: u t sin pi / ;
: v t cos pi / ;
.4 u + .8 v + x y s
.3 u - .7 v - x y s
