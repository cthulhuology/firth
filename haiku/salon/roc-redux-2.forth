: y x t 5 / 25 mod - 10 * 0.75 sin * sin 20 / y + ;
: n 12 ; \ number of spikes
: alpha pi 10 / ;  
: x0 0.25 ; ( 太陽x座標 )
: y0 0.75 ; ( 太陽x座標 )
: r0 t 10 / 1 10 / mod 1 20 / + ; 
: theta x x0 - y y0 - atan2 pi + ; ( 太陽的角度 )
: r x x0 - dup * y y0 - dup * + sqrt ; ( 半徑 )
: beta theta pi n / 2 * mod pi n / - abs ; ( 太陽尖尖 )
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; ( 呈現太陽尖

尖狀 )

x 0.5 > y 0.5 > y 1 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 
\ 太陽圖形 + 紅色
b r > r 0.1 > and r 0.09 < or    \ 綠
x 0.5 < y 0.5 > y 0.999 < and and             \ 藍
t
sin 3 / 0.75 +
