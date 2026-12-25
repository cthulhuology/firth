\ 圓與洞

\ 從 xo,yo 到 x,y 的 距離
: r ( xo yo -- r ) 
  y - 2 ** swap x - 2 ** + sqrt ;

\ 在 xo,yo 半徑 ro 的 圓
: c ( xo yo ro -- c ) 
  push r pop < + ;

\ 在 xo,yo 半徑 ro 的 洞
: h ( xo yo ro -- h ) 
  push r pop > * ;

: p0 .20 .20 ; : p1 .80 .20 ;
: p2 .20 .80 ; : p3 .80 .80 ;
: p4 .35 .35 ; : p5 .65 .35 ;
: p6 .35 .65 ; : p7 .65 .65 ;
: p8 .50 .50 ;
: c1 .10 c ; : c2 .05 c ; : c3 .30 c ;
: h1 .10 h ; : h2 .05 h ;

0 p8 c3  p8 h2  p4 h1  p5 h1
  p6 h1  p7 h1  p0 c1  p1 c1
  p6 c2  p7 c2
0 p3 c1  p0 c1  p4 c2  p7 c2
0 p2 c1  p1 c1  p6 c2  p5 c2
