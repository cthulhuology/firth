: sinus ( scale freq )
  t * sin *
;
: xy
  0.4 0.13 sinus
  x + 0.5 -
  0.4 0.17 sinus
  y + 0.5 -
;
: d
  xy dup * >r dup * r> +
  sqrt
;
: band
  d 6 *
;
: arm
  xy atan2
  d + 
  over *
  t - *
  sin
  band pi * sin *
;
5 arm 3 arm 2 arm
