: xc 0 @ ; .5 0 ! 
: yc 1 @ ; .5 1 ! 
: r1 2 @ ; .4 2 ! 
: yt yc .2 + ; : yb yc .2 - ;
: r2 r1  2 / ; : r3 r1  8 / ;
: 距 ( dx dy -- 距離 )
  dup * swap dup * + sqrt ;
: 圓 ( 半徑 -- )
  x xc - y yc - 距 > ;
: 圈 ( 半徑 -- )
  dup .005 + 圓 swap 圓 - ;
: 左 ( -- )
  x xc < ;
: 半 ( -- )
  r1 圓 左 * ;
: 首 ( 高度 -- )
  xc x -
  swap y - 距 r2 < ;
: 眼 ( 高度 -- )
  xc x - swap y - 距 r3 < ;
: 大 r1 ;
: 上 yc r1 2 / + ;
: 下 yc r1 2 / - ;
: + + 1 min ;
: - - 0 max ;
: 易 ( x y r -- ) 2 ! 1 ! 0 !
  大 圈      半 +
  上 首 + 下 首 -
  上 眼 - 下 眼 + ;
: x x 3 * 1 mod ;
: y y 3 * 1 mod ;
.5 .5 .4 易
