: 2pi 2 pi * ;
: a ( -- a )  y .7 -  x .5 -
  atan2 2pi / .25 + 1 mod ;
: r ( -- r )  y .7 - 2 **  x .5 -  2 **
  + .5 ** ;
: f 1 swap - ;
a r + .5 <  a f r + .5 <  +
