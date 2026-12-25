: f t pi 2 * mod ; \ 頻率
: xf x pi 2 * * ; \ 波形變化量
: w 0.1 ; \ 振幅

\ 正弦曲線
: y xf f + sin w * y + ; \ y = 振幅*sin(頻率+波形變化量)

\ 座標中央
: x0 x 10 * 5 - ; 
: y0 y 10 * 5 - ;

: r push dup * pop dup * + sqrt ; \ 計算半徑
: circle push push push x0 pop + y0 pop + r pop < ; \ 畫圓 ( x y r )

\ 5個圓環
: blue 2.5 -.5 1.2 circle 2.5 -.5 1 circle not and ;
: yellow 1.25 .5 1.2 circle 1.25 .5 1 circle not and ;
: black 0 -.5 1.2 circle 0 -.5 1 circle not and ;
: green -1.25 .5 1.2 circle -1.25 .5 1 circle not and ;
: red -2.5 -.5 1.2 circle -2.5 -.5 1 circle not and ;
 
\ 顏色反轉
black blue green or or not
black blue red or or not
black red yellow green or or or not

\ alpha值
y .2 > y .8 < and \ 旗子比例3:5
