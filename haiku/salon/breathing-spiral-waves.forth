\ {{ Add a wave by DarkstarAG
: x x ;
( : y x .5 - t cos y .5 * cos 2 / 1 + - * ; )
: y x t 3 / 1.57 4 / mod - 30 * 1 cos * cos 40 / y + ;
\ }} Add a wave


: dist
 y - dup *  swap
 x - dup *
 + sqrt
;

: white dup dup ;

  0.5 0.5 dist t sin 2 + 35 * *
    t 10 *
    t sin 10 *
   +
   2 pi *
  mod
 +
 x 0.5 - y 0.5 - atan2
+
sin

white
