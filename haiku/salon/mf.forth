: 5pi 5 pi * ;
: d dup * swap dup * + sqrt
  t 2pi / sin 5 / +
;
: s push - swap pop - 2dup d
push atan2 0.06 * r@ +
200 * sin 1 pop - * ;
: ss push - swap pop - 2dup d
push atan2 0.06 * r@ +
200 * sin pop * ;
.5 .7 x y s
.5 .3 x y ss
