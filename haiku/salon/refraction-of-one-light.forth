( greets:
  DarkstarAG BradN Manwe 陳爽 ting Stainless
  ... and anyone i forget. keep at it! )

: xp t pi * 56 / sin .47 * ;
: yp t pi * cos .3 * ;
: d dup * swap dup * + sqrt ;
: p y .5 - + swap x .5 - + d 1 swap - 5 pow ;
: col dup dup .1 > swap .8 < and swap .2 -
  8 * * ;
xp yp p xp negate yp negate p + col
dup 1 pow dup rot swap .1 +
