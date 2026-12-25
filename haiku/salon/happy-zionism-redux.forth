\ give center pos
: o .5 .5 ;
\ give band width
: w .25 ;
\ make a band
: b ( pos deg width -- band )
  >r 180 / pi * >r
  y swap - r@ cos * swap
  x swap - r> sin * -
  abs r> < ;
o 0 w b o 60 w b o -60 w b
