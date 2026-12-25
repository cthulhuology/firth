\ 點線測試 ( 過兩點直線維持 固定粗細 )

: 線粗 .01 ; 

\ 2 倍 圓周率
: 2pi pi pi + ;

\ 從 rstack 取出 a b 到 dstack
: 2>r \ a b ; -- ; b a
  >r >r ;

\ 從 rstack 取出 a b 到 dstack
: 2r> \ ; b a -- a b ;
  r> r> ;

\ 從 rstack 複製 a b 到 dstack
: 2r@ \ ; b a -- a b ;
  r> dup r@ rot >r ;

\ dstack 上 兩對數 位置互換
: 2swap \ a b c d -- c d a b
  >r -rot r> -rot ;

\ 複製 dstack 第二對數
: 2over \ a b c d -- a b c d a b
  2>r 2dup 2r> 2swap ;

\ 複製 dstack 上 4 個數
\ ( a b c d -- a b c d a b c d )
: 4dup 2over 2over ;

\ v"=L if v<L, v"=U if v>U
: 間 ( v L U -- v" )
  2dup > if swap then
  >r ( v L )
  max r> ( v' U )
  min ( v" ) ;
 
\ 0 到 1 變化的 f 放大 n 倍取 小數
: 摺 ( f n -- f ) \ f 的 n 摺
  * 1 mod ;

\ f 等於 v 的 線
: 線 ( f v d -- 線 ) \ f=v 線
  -rot - abs > ;

\ 過 x1,y1 與 x2,y2 的 直線 或 點
: 兩點線 ( x1 y1 x2 y2 -- 線 )
  >r over r> ( x1 y1 x2 y1 y2 )
  - ( x1 y1 x2 y1-y2 )
  >r ( x1 y1 x2 )
  >r over r> ( x1 y1 x1 x2 )
  - ( x1 y1 x1-x2 ) dup
  if \ x1-x2<>0 非垂直線
   r> swap ( x1 y1 y1-y2 x1-x2 )
   / ( x1 y1 斜率 )
   >r swap r@ * - ( y軸交點 )
   r@ ( y軸交點 斜率 )
   x * + y ( y軸交點+斜率*x y )
   r> 2 ** 1 + sqrt
 \ 線粗修正係數 斜率平方加一後開根號
   線粗 2 / * 線
  else \ x1-x2=0 垂直線 或 一個點
   drop r> ( x1 y1 y1-y2 )
   if \ y1-y2<>0 垂直線
    drop x ( x1 x ) 線粗 2 / 線 
   else \ y1-y2=0 一個點
    ( x1 y1 ) y 線粗 2 / 線 swap x 線粗 2 / 線 *
   then
  then ;

\ 在點 p1 角度為 a1 的 方向
: 點角向 \ x1 y1 a1 -- 方向
  .25 - \ 向上
  2pi * \ 值域 -pi 到 pi
  >r y - 
  swap x - atan2 r> +
  pi + cos
  dup 0 < if drop 0 then ;

\ 在點 p1 角度為 a1 方向 的 線
: 點角線 \ x1 y1 a1 -- 線
  >r
  2dup r@ .5 + 點角向
  -rot swap \ m y1 x1
  r> .25 - \ 向上
  2pi * \ 值域 -pi 到 pi
  dup >r
  sin x rot - * \ m y1 fx
  swap \ m fx y1
  r> cos y rot - * \ m fx fy
  + abs 1.003 - 200 **
  \ m 角a心線 
  * 0 1 間 ;

\ p1 到 p2 的連線 角度
: 兩點角 ( x1 y1 x2 y2 -- 角 )
  >r swap r> - \ x1 x2 y1-y2
  -rot - swap \ x1-x2 y1-y2
  atan2 2pi / ;

\ p1 到 p2 的連線 方向
: 兩點向 2over 兩點角 點角向 ;

\ p1 到 p2 的連線
: 兩點連線 \ x1 y1 x2 y2 -- 線
  4dup 兩點線 \ x1 y1 x2 y2 線
  >r \ x1 y1 x2 y2
  4dup 兩點向 \ x1 y1 x2 y2 向1
  >r \ x1 y1 x2 y2
  2swap 兩點向 \ 向2
  r> r> * * ;

\ p0 x0,y0 到 任意點 p x,y 的 距離
: r \ x0 y0 -- r
  y - dup * swap x - dup *
  + sqrt ;

\ p0 x0,y0 到 任意點 p x,y 的 角度
: a \ x0 y0 -- a
  y swap - swap x swap - atan2
  2pi / ;

\ 中心點 p0 及 測試點 p1 p2 p3
: p0 mx my ; : p1 .6 .8 ;
: p2 .1 mx + .2 my +  ; : p3 .7 .2 ;

0 \ 紅色亮度 0

\ ( 測試0 底圖 10*10 格線
: 底圖格線
  x 10 摺 .05 <  y 10 摺 .05 <
  + ;
  底圖格線 +
\ )

\ ( 測試1 p1 與 p2 的連線
  p1 p2 兩點連線 +
\ )

\ ( 測試2 p0 線 與 p1 到 p2 同方向 
: a1 p1 p2 兩點角 ;
  p0 a1   \ t 10 / +      \ 順時鐘慢轉
  點角線  \ p0 r .5 < * \ 長度 .5
  +
\ )

\ ( 測試3 p2 與 p3 的連線
  p2 p3 兩點線
  p2 p3 兩點向
  p3 p2 兩點向 * * +
\ )

\ ( 測試4 p1 與 p3 的連線
: a3 p3 p1   兩點角 ;
  p1 p3      兩點線
  p1 a3      點角向 * 
  p3 a3 .5 + 點角向 * +
\ )

\ ( 測試5 圓與洞
: 圓 r .03 < ;
: 反 1 swap - ;
: 洞 圓 反 ;
  p0 圓 + p1 圓 - p2 圓 -
0 p1 圓 +
0 p2 圓 +
0 p3 洞 +
\ )
