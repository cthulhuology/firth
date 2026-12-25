: y x t 3 / 10.2 3 / mod - 20 * 0.20 cos * cos 100 / y + 0.005 + ;
: n 12 ; \ 
: alpha pi 60 / ; 
: x0 0.25 ; ( 太陽x座標 )
: y0 0.75 ; ( 太陽x座標 )
: r0 0.20 ; 
: theta x x0 - y y0 - atan2 pi + ; ( 太陽的角度 )
: r x x0 - dup * y y0 - dup * + sqrt ; ( 半徑 )
: beta theta pi n / 2 * mod pi n / - abs ; ( 光芒 )
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; ( 閃耀 )

x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 
b r > r 0.1 > and r 0.09 < or
x 0.5 < y 0.5 > y 0.995 < and and 
