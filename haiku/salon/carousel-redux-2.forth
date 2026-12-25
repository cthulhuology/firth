: 2pi 2 pi * ;
\ get center as pos
: o .5 .5 ;
\ get angle from pos to x,y 
: a ( pos -- a )
  y swap - swap x swap -
  atan2 2pi / 1 mod ;
\ make t as angle, range 0 to 1
: t+ t 8 / 1 mod + ;
\ make v as n folds
: fold ( v n -- fold )
  * 1 mod ;
o a t+ 6 fold .5 < dup 1
