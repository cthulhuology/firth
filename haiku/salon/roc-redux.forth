: y x t 9 / 10.2 3 / mod - 15 * 0.15 cos * cos 50 / y + 0.005 + ;
: n 50 ; \ number of spikes
: alpha pi 60 / ; \ half of spike angle
: x0 0.25 ; ( 太陽x座標 )

: y0 0.75 ; ( 太陽x座標 )
: r0 t 23 / 1 5 / mod 1 30 / + ;  
: theta x x0 - y y0 - atan2 pi + ; ( 太陽的角度 )
: r x x0 - dup * y y0 - dup * + sqrt ; ( 半徑 )
: beta theta pi n / 2 * mod pi n / - abs ; ( 太陽尖尖 )
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; ( 呈現太陽尖尖狀 )

x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 
\ 太陽圖形 + 紅色
b r > r 0.1 > and r 0.09 < or    \ 綠
x 0.5 < y 0.5 > y 0.995 < and and              \ 藍
t cos 1 + 3 / +
t 2.7 * cos 1 + 5 / +
t dup floor - pi * 2 *
+ sin
over 9 * 4 ** 
swap .1 max .1 - * 9 * 3 min
.9
