\ 6th try
: x x 2 * .5 - ; : y y 2 * .5 - ; \ 縮小置中
: r ( X Y -- r ) y .5 - swap - 2 ** x .5 - rot - 2 ** + sqrt ;
: 2pi pi pi + ;
: a ( X Y -- a ) y .5 - swap - x .5 - rot - atan2 pi + 2pi / .5 + 1 mod ;
: u ( X Y A -- u ) >r 2dup r -rot a r> - 2pi * cos * ;
: v ( X Y A -- v ) >r 2dup r -rot a r> - 2pi * sin * ;
: 洞 ( X Y -- ) r .03 > ;
: 格 .125 mod .01 > * ;
: 綠 ( X Y -- ) 2dup
  x rot - x 格 ( y x-X ) y rot .25 - - y 格 ( x-X y-Y ) >r
  dup r@ + 1 > over r@ - 0 < * r@ 1 < *
  swap drop r> drop rot rot 洞 * ;
: 藍 ( X Y -- ) 2dup
  x rot .375 - - x 格 ( y x-X ) y rot .25 - - y 格 ( x-X y-Y ) >r
  dup r@ - 0 > over r@ + 1.5 > * over 1 < *
  swap drop r> drop rot rot 洞 * ;
: 紅 ( X Y -- ) 2dup
  x rot .25 - - x 格 ( y x-X ) y rot - y 格 ( x-X y-Y ) >r
  dup r@ - 0 > over r@ + 1.5 < * over r@ - .5 < * over r@ + 1 > *
  swap drop r> drop rot rot 洞 * ;
: 黃 ( X Y -- ) 2dup
  x rot .25 + - x 格 ( y x-X ) y rot - y 格 ( x-X y-Y ) >r
  dup r@ + 1 < over r@ - 0 < * over 0 > *
  swap drop r> drop rot rot 洞 * ;
: 青 ( X Y -- ) 2dup
  x rot - x 格 ( y x-X ) y rot .125 + - y 格 ( x-X y-Y ) >r
  r@ .25 > over r@ - 0 > * over r@ + 1 < *
  swap drop r> drop rot rot 洞 * ;
: 紫 ( X Y -- ) 2dup
  x rot .125 + - x 格 ( y x-X ) y rot .375 + - y 格 ( x-X y-Y ) >r
  r@ .25 < over r@ - 0 > * over r@ - .5 < * r@ 0 > *
  swap drop r> drop rot rot 洞 * ;
: 桔 ( X Y -- ) 2dup
  x rot .25 - - x 格 ( y x-X ) y rot .25 + - y 格 ( x-X y-Y ) >r
  dup r@ - .5 > over 0 > * over 1 < * r@ 0 > *
  swap drop r> drop rot rot 洞 * ;
: 綠 -.25 .5 綠 ;
: 黃 -.5 0 黃 ;
: 藍 .625 .5 藍 ;
: 紅 .3125 .1875 紅 ;
: 青 0 -.125 青 ;
: 紫 -.125 -.625 紫 ;
: 桔 .5 -.25 桔 ;
: 靜 綠 黃 藍 紅 青 紫 桔 + + + + + + ;
: 座標平移 ( X Y -- x' y' )
  x .5 - rot - ( Y x-.5-X ) y -.5 + rot - ( x-.5-X y-.5-Y ) ;
: >極座標 ( X Y A -- 洞 r a ) >r 2dup 洞 -rot ( 洞 X Y ) 座標平移 ( 洞 x' y' )
  over 2 ** over 2 ** + sqrt -rot ( 洞 r' x' y' ) swap atan2 2pi / r> - 1 mod ( 洞 r a ) ;
: 極座標> ( r a -- x" y" ) 2pi * ( r a' ) 2dup cos * -rot ( r*cos(a') r a' ) sin * ( r*cos(a') r*sin(a') ) ;
: 座標轉換 ( X Y A -- x" y" ) >極座標 ( 洞 r a ) 極座標> ( 洞 x" y" ) ;
: 秒動角度 t 60 / negate ;
: 綠 ( X Y A -- ) 座標轉換 ( 洞 x" y" )
  2dup + -.25 > -rot      ( 洞 x"+y">-.25 x" y" )
  dup >r - .25 <          ( 洞 x"+y">-.25 x"-y"<.25 )
  r> .25 <                ( 洞 x"+y"<-.25 x"-y"<.25 y"<.25 )
  * * * ;
: 綠 -.25 .5 秒動角度 綠 ; \ 綠
: 黃 ( X Y A -- ) 座標轉換 ( 洞 x" y" )
  2dup - .25 < -rot       ( 洞 x"-y"<.25 x" y" )
  over >r + .25 < r>      ( 洞 x"-y"<.25 x"+y"<.25 x" )
  -.25 >                  ( 洞 x"-y"<.25 x"+y"<.25 x">-.25 )
  * * * ;
: 黃 -.5 0 秒動角度 黃 ; \ 黃
: 藍 ( X Y A -- ) 座標轉換 ( 洞 x" y" )
  2dup - -.125 > -rot     ( 洞 x"-y">-.125 x" y" )
  over >r + -.125 > r>    ( 洞 x"-y">0 y"<.25 x" )
  .125 <                  ( 洞 x"-y">0 y"<.25 x">-.25 )
  * * * ;
: 藍 .625 .5 秒動角度 藍 ; \ 藍
: 紅 ( X Y A -- ) 座標轉換 ( 洞 x" y" )
  2dup - -rot +           ( 洞 x"-y" x"+y" )
  dup -.25 > swap         ( 洞 x"-y" x"+y">-.25 x"+y" )
  .25 < rot               ( 洞 x"+y">-.25 x"+y"<.25 x"-y" )
  dup .25 < swap          ( 洞 x"+y">-.25 x"+y"<.25 x"-y"<.25 x"-y" )
  -.25 >                  ( 洞 x"+y">-.25 x"+y"<.25 x"-y"<.25 x"-y">-.25 )
  * * * * ;
: 紅 .3125 .1875 秒動角度 紅 ; \ 紅
: 青 ( X Y A -- ) 座標轉換 ( 洞 x" y" )
  2dup + .125 < -rot      ( 洞 x"+y"<.125 x" y" )
  dup >r - -.125 >        ( 洞 x"+y">-.25 x"-y">-.125 )
  r> -.125 >              ( 洞 x"+y"<-.25 x"-y"<-.125 y">-.125 )
  * * * ;
: 青 0 -.125 秒動角度 青 ; \ 青
: 紫 ( X Y A -- ) 座標轉換 ( 洞 x" y" )
  swap over -             ( 洞 y" x"-y" )
  dup -.25 > swap         ( 洞 x"-y">-.25 x"-y" )
  .25 < rot               ( 洞 x"-y">-.25 x"-y"<.25 y" )
  dup .125 < swap         ( 洞 x"-y">-.25 x"-y"<.25 y" y"<.125 y" )
  -.125 >                 ( 洞 x"-y">-.25 x"-y"<.25 y" y"<.125 y">-.125 )
  * * * * ;
: 紫 -.125 -.625 秒動角度 紫 ; \ 紫
: 桔 ( X Y A -- ) 座標轉換 ( 洞 x" y" )
  2dup - 0 > rot          ( 洞 x"-y">0 x" y" )
  .25 < rot               ( 洞 x"-y">0 y"<.25 x" )
  -.25 >                  ( 洞 x"-y">0 y"<.25 x">-.25 )
  * * * ;
: 桔 .5 -.25 秒動角度 桔 ; \ 桔
  靜 黃 藍 紅 紫 + + +
