: x x 2 * ; ( x 從 0 到 1 變為 從 0 到 2 )
: y y 2 * ; ( y 從 0 到 1 變為 從 0 到 2 )
: x x 1 - ; ( x 從 0 到 2 變為 從 -1 到 1 )
: y y 1 - abs ; ( y 從 0 到 2 變為 從 1 到 0 到 1 )
: a x y atan2 ; ( a 為 0,0 到 x,y 的 角度 )
( a cos 為 0,0 到 x,y 的 距離為 1 時之 餘旋 )
y abs a cos <  ( 紅 pizza )
dup ( 綠 pizza ) dup ( 藍 pizza )

