\ 設中心為座標原點
: x x .5 - ; : y y .5 - ;
\ 中心到 x,y 距離
: r x x * y y * + sqrt ;
\ 中心到 x,y 角的徑度
: a y x atan2  ;
: spiral a over / r + * sin ;
99 spiral 96 spiral 93 spiral
