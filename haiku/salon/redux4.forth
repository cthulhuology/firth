(      綠  黃  藍  紅  青  紫  桔
  紅   0   1   0   1   0   1   1
  綠   1   1   0   0   1   0  .5
  藍   0   0   1   0   1   1   0
)
: x x 2 * .5 - ; : y y 2 * .5 - ; \ 縮小置中
: 綠 ( X Y -- )
  x rot - ( y x-X ) y rot - ( x-X y-Y ) >r
  dup r@ + 1 > over r@ - 0 < * r@ 1 < *
  swap drop r> drop ;
: 黃 ( X Y -- )
  x rot - ( y x-X ) y rot - ( x-X y-Y ) >r
  dup r@ + 1 < over r@ - 0 < * over 0 > *
  swap drop r> drop ;
: 藍 ( X Y -- )
  x rot - ( y x-X ) y rot - ( x-X y-Y ) >r
  dup r@ - 0 > over r@ + 1.5 > * over 1 < *
  swap drop r> drop ;
: 紅 ( X Y -- )
  x rot - ( y x-X ) y rot - ( x-X y-Y ) >r
  dup r@ - 0 > over r@ + 1.5 < * over r@ - .5 < * over r@ + 1 > *
  swap drop r> drop ;
: 青 ( X Y -- )
  x rot - ( y x-X ) y rot - ( x-X y-Y ) >r
  r@ .25 > over r@ - 0 > * over r@ + 1 < *
  swap drop r> drop ;
: 紫 ( X Y -- )
  x rot - ( y x-X ) y rot - ( x-X y-Y ) >r
  r@ .25 < over r@ - 0 > * over r@ - .5 < * r@ 0 > *
  swap drop r> drop ;
: 桔 ( X Y -- )
  x rot - ( y x-X ) y rot - ( x-X y-Y ) >r
  dup r@ - .5 > over 0 > * over 1 < * r@ 0 > *
  swap drop r> drop ;
: 動 dup t sin * + ;
: 綠 -.07 動  .25 動 綠 ;
: 黃 -.21 動  .11 動 黃 ;
: 藍  .21 動  .23 動 藍 ;
: 紅  .07 動  .11 動 紅 ;
: 青 -.07 動 -.04 動 青 ;
: 紫 -.27 動 -.23 動 紫 ;
: 桔  .14 動 -.14 動 桔 ;
: tangram 
( 紅 )      黃     紅       紫   桔          + + + 
( 綠 )  綠  黃         青        桔   .5 *   + + + 
( 藍 )          藍     青   紫               + + 
;
tangram
