: n 12 ; : r .4 ;
: 2pi 2 pi * ;
\ get center as pos
: xo .5 ; : yo .5 ; : o xo yo ;
\ distance from pos to x,y
: d ( pos -- r )
 y - 2 ** swap x - 2 ** + sqrt ;
\ angle from pos to x,y 
: a ( pos -- a )
  y swap - swap x swap -
  atan2 2pi / 1 mod ;
: 摺 ( v n -- 摺 ) * 1 mod ;
\ divide v as n level
: level ( v n -- level )
  dup push * dup 1 mod - pop / ;
: 頂點方向 ( n -- ) push
  o a .5 r@ / + pop level ;
: 頂點位置 ( n -- ) 頂點方向 2pi *
  dup  cos r * xo +
  swap sin r * yo + ;
: 頂點畫圓 頂點位置
  d .05 < ;
n 頂點畫圓
o a .5 n / + n 摺 
n 3 / 頂點畫圓 +
dup
o d dup .5 < over .2 > * swap .9 * +
