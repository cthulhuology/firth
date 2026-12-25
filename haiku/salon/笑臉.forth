: x0 x 10 * 5 - ; 
: y0 y 10 * 5 - ; \ 座標中央

: r push dup * pop dup * + sqrt ; \ 計算半徑
: circle push push push x0 pop + y0 pop + r pop < ; \ 畫圓 ( x y r )

: face 0 0 2 circle .75 -.5 .4 circle  -.75 -.5 .4 circle or not and ;
: laugh 0 .2 1.3 circle y0 -.3 < and not ;

face \ R
face laugh and \ G
