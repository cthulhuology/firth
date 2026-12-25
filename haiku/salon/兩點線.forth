: 2pi pi pi + ; \ 2 倍 圓周率
: 2/ 2 / ; : 1- 1 - ;
: 線 ( r v -- 線 ) \ r=v 線
  - abs .01 < ;

: 摺 ( v n -- v ) \ v 的 n 摺 對應值
  * 1 mod ;

: 兩點線 ( x1 y1 x2 y2 -- line )
  >r over r> ( x1 y1 x2 y1 y2 )
  - ( x1 y1 x2 y1-y2 )
  >r ( x1 y1 x2 )
  >r over r> ( x1 y1 x1 x2 )
  - ( x1 y1 x1-x2 ) dup
  if
   r> swap ( x1 y1 y1-y2 x1-x2 )
   / ( x1 y1 a )
   >r swap r@ * - r> ( b a )
   x * + y 線 
  else drop r> ( x1 y1 y1-y2 )
   if drop x 線 
   else ( x1 y1 ) y 線
    swap x 線 *
   then
  then ;
: 線粗 .01 ;
: 點角向 \ x1 y1 a -- 圖
  .25 - \ 向上
  1 mod
  2pi * \ 值域 -pi 到 pi
  >r y - swap x - atan2 r> +
  pi + cos ;
: 點角線 \ x0 y0 a -- 圖
  .25 - \ 向上
  1 mod
  2pi * \ 值域 -pi 到 pi
  >r
  2dup r@ 點角向
  -rot swap \ m y0 x0
  r@ sin x rot - * \ m y0 fx
  swap \ m fx y0
  r> cos y rot - * \ m fx fy
  + abs 1- 線粗 2/ - 15000 **
  \ m 角a心線 
  * ;


: x1 .1 ; : y1 .4 ;
: x2 .6 ; : y2 .8 ;
: a1 x2 x1 - y2 y1 - atan2
  2pi / ;
\ 紅色參考格線
  x 10 摺 .05 <
  y 10 摺 .05 < +
\ 綠色點角線
  .5 .5 a1 點角線 +
\ 綠色兩點線
  x1 y1 x2 y2 兩點線
\ 藍色兩點區間
  x1 y1 a1 .5 + 點角向
  x2 y2 a1 點角向 *
\ )
