\ 中心點 p0 及 測試點 p1 p2 p3
: p0 .5 .5 ; : p1 .6 .8 ;
: p2 .1 .4 ; : p3 .9 .2 ;
\ 0 到 1 變化的 f 放大 n 倍取 小數
\ p0 x0,y0 到 任意點 p x,y 的 距離
: r \ x0 y0 -- r
  y - dup * swap x - dup *
  + sqrt ;
\ p0 x0,y0 到 任意點 p x,y 的 角度
: 2pi pi pi + ;
: a \ x0 y0 -- a
  y swap - swap x swap - atan2
  2pi / ;
: 摺 ( f n -- f ) \ f 的 n 摺
  * 1 mod ;
0
p0 r 2.4 摺 .1 < +
p1 r .11 < +
p1 a 6 摺 +
p2 r .2 < p2 a 9 摺 +
p3 r .4 < p3 a 5 摺 +
\ )
