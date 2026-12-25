\ 5th try 增加/取消 前置反斜線及空格 起動/停止 此段落
(      綠  黃  藍  紅  青  紫  桔
  紅   0   1   0   1   0   1   1
  綠   1   1   0   0   1   0  .5
  藍   0   0   1   0   1   1   0
)
: x x 2 * .5 - ; : y y 2 * .5 - ; \ 縮小置中
: r ( X Y -- r ) y .5 - swap - 2 ** x .5 - rot - 2 ** + sqrt ;
: c ( X Y -- ) r .03 > ;
: 格 .125 mod .01 > * ;
: 綠 ( X Y -- ) 2dup
  x rot - x 格 ( y x-X ) y rot .25 - - y 格 ( x-X y-Y ) >r
  dup r@ + 1 > over r@ - 0 < * r@ 1 < *
  swap drop r> drop rot rot c * ;
: 藍 ( X Y -- ) 2dup
  x rot .375 - - x 格 ( y x-X ) y rot .25 - - y 格 ( x-X y-Y ) >r
  dup r@ - 0 > over r@ + 1.5 > * over 1 < *
  swap drop r> drop rot rot c * ;
: 紅 ( X Y -- ) 2dup
  x rot .25 - - x 格 ( y x-X ) y rot - y 格 ( x-X y-Y ) >r
  dup r@ - 0 > over r@ + 1.5 < * over r@ - .5 < * over r@ + 1 > *
  swap drop r> drop rot rot c * ;
: 黃 ( X Y -- ) 2dup
  x rot .25 + - x 格 ( y x-X ) y rot - y 格 ( x-X y-Y ) >r
  dup r@ + 1 < over r@ - 0 < * over 0 > *
  swap drop r> drop rot rot c * ;
: 青 ( X Y -- ) 2dup
  x rot - x 格 ( y x-X ) y rot .125 + - y 格 ( x-X y-Y ) >r
  r@ .25 > over r@ - 0 > * over r@ + 1 < *
  swap drop r> drop rot rot c * ;
: 紫 ( X Y -- ) 2dup
  x rot .125 + - x 格 ( y x-X ) y rot .375 + - y 格 ( x-X y-Y ) >r
  r@ .25 < over r@ - 0 > * over r@ - .5 < * r@ 0 > *
  swap drop r> drop rot rot c * ;
: 桔 ( X Y -- ) 2dup
  x rot .25 - - x 格 ( y x-X ) y rot .25 + - y 格 ( x-X y-Y ) >r
  dup r@ - .5 > over 0 > * over 1 < * r@ 0 > *
  swap drop r> drop rot rot c * ;
: 綠 -.25 .5 綠 ;
: 黃 -.5 0 黃 ;
: 藍 .625 .5 藍 ;
: 紅 .3125 .1875 紅 ;
: 青 0 -.125 青 ;
: 紫 -.125 -.625 紫 ;
: 桔 .5 -.25 桔 ;
: tangram 
( 紅 )      黃     紅       紫   桔          + + + 
( 綠 )  綠  黃         青        桔   2 /    + + + 
( 藍 )          藍     青   紫               + + 
;
tangram
