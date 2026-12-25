: n 12 ; \ number of spikes
: alpha pi 10 / ; \ half of spike angle
: x0 0.25 ; ( 太陽x座標 )
: y0 0.75 ; ( 太陽x座標 )
: r0 0.15 ; 
: theta x x0 - y y0 - atan2 pi + ; ( 太陽的角度 )
: r x x0 - dup * y y0 - dup * + sqrt ; ( 半徑 )
: y1 r theta sin * ;
: x1 r theta cos * ;
: y y1 t 2 / 10 3 / mod - 15 * cos 50 / x1 + 0.25 + ;
: beta theta pi n / 2 * mod pi n / - abs ; ( 太陽尖尖 )
: b r0 alpha sin * alpha cos beta sin * beta cos  alpha sin * + / ; ( 呈現太陽尖尖狀 )

x 0.5 > y 0.025 > y 0.95 < and and x 0.5 < y 0.5 > y 0.95 < and and or
b r > r 0.1 > and r 0.09 < or or 
\ 太陽圖形 + 紅色
b r > r 0.1 > and r 0.09 < or    \ 綠
x 0.5 < y 0.5 < y 0.025 > and and              \ 藍
