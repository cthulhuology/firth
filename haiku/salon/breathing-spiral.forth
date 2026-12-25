: dist
 y - dup *  swap
 x - dup *
 + sqrt
;

: white dup dup ;

  0.5 0.5 dist 75 *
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
