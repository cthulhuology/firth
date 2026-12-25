( How to add rotation to any haiku: )
: x' t cos x .5 - * t sin y .5 - * - ;
: y' t sin x .5 - * t cos y .5 - * + ;
: x x' .5 + ; : y y' .5 + ;

\ derived from "Clock Cutout"
: 橫心 x .5 - ; \ 橫軸 -.5 ~ .5 
: 縱心 y .5 - ; \ 縱軸 -.5 ~ .5
: x ( t -- x(t) ) dup cos 橫心 *
  swap sin 縱心 * - ; \ 橫軸向右正
: y ( t -- y(t) ) dup sin 橫心 *
  swap cos 縱心 * + ; \ 縱軸向上正
: 畫針 ( t p1 p2 -- v ) >r >r >r
  r@ ( t ) y abs 1.012 - negate 
  200 **
  r> ( y(t) t ) x
  r> ( y(t) x(t) p2 ) - abs
  r> ( y(t) x'(t) p1 ) < * ;
: 轉角 2 * 1.5 + pi * ;
: 秒針 t floor 60 / 轉角
  .14 .23 畫針 10 / ;
: 分針 t     3600 / 轉角
  .12 .17 畫針  3 / ;
: 時針 t    43200 / 轉角
  .05 .11 畫針      ;
: 心 橫心 縱心 ; : sq dup * ;
: r 心 sq swap sq + sqrt ;
: 時標 心 atan2  6 * .5 pi * +
  sin abs 9 ** 
  r .39  > r .43 < *  * + ;
: 分標 心 atan2 30 * .5 pi * +
  sin abs 9 **
  r .422 > r .43 < *  * + ;
: flip 1 swap - ;
: 秒標 分標 ;
秒針 秒標 ( 紅 ) 分針 分標 ( 綠 )
時針 時標 ( 藍 )
: 去框 橫心 2 * sq 縱心 2 * sq
  + 9 ** flip ; 去框
