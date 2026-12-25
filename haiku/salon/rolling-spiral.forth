: 2pi 2 pi * ;
: d dup * swap dup * + sqrt
  t 2pi / sin 5 / +
;
: s push - swap pop - 2dup d
push atan2 0.01 * r@ +
200 * sin 1 pop - * ;
: u t sin pi / ;
: v t cos pi / ;
.5 u + .5 v + x y s
.5 u - .5 v - x y s
