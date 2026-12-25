: n 7 ; : r .3 ; : 2pi 2 pi * ;
\ get center as pos
: xo .5 ; : yo .5 ; : o xo yo ;
\ distance from pos to x,y
: d ( pos -- r )
 y - 2 ** swap x - 2 ** + sqrt ;
\ angle from pos to x,y 
: a ( pos -- a )
  y swap - swap x swap -
  atan2 2pi / 1 mod ;
\ make v as n level
: level ( v n -- level )
  dup push * dup 1 mod - pop / ;
: 頂點方向
  o a n level .5 n / + ;
: 頂點位置 頂點方向 2pi *
  dup  cos r * xo +
  swap sin r * yo + ;
: 頂點畫圓 頂點位置
  d .09 < ;
頂點畫圓
o a n level
dup
o d .5 <
