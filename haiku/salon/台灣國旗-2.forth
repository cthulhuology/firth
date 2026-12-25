: y x t 3 / 10.2 3 / mod - 15 * 0.15 cos * cos 40 / y + 0.01 + ;
: n 12 ; \ number of spikes
 
: alpha pi 9 / ; \ half of spike angle
: x0 0.25 ; ( 太陽x座標 )
: y0 0.75 ; ( 太陽y座標 )
: r0 0.15 ; 
: theta x x0 - y y0 - atan2 pi + ; ( 太陽的角度 )
: r x x0 - dup * y y0 - dup * + sqrt ; ( 半徑 )
: beta theta pi n / 2  * mod pi n /  - abs ; ( 太陽尖尖 )
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; ( 呈現太陽尖尖的形狀 )

x 0.5 > y 0.5 > y 0.98 < and and y 0.04 > y 0.5 < and or
b r > r 0.1 > and r 0.088 < or or 
\ 太陽圖形 + 紅色
b r > r 0.1 > and r 0.088 < or \ 綠色
x 0.5 < y 0.5 > y 0.980 < and and \ 藍色
