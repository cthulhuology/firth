: xy
  x .3333 - y 0.3333 -
;
: d2
  dup * >r dup * r> +
;
: arm
  xy atan2
  xy d2 + 
  over * t -
 * sin
;
5 arm 3 arm 2 arm
