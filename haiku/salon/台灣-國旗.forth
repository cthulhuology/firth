: y x t 0.5 / 10.2 3 / mod - 15 * 0.15 cos * cos 50 / y + 0.005 + ;
: n 8 ; 
: alpha pi 10 / ; 
: x0 0.25 ; ( 太陽x座標 )
: y0 0.75 ; ( 太陽x座標 )
: r0 0.15 ; 
: theta x x0 - y y0 - atan2 pi + ; 
: r x x0 - dup * y y0 - dup * + sqrt ; 
: beta theta pi n / 1 * mod pi n / - abs ; ( 太陽尖尖 )
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; ( 呈現太陽尖尖狀 )

x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 

b r > r 0.1 > and r 0.09 < or 
x 0.5 < y 0.5 > y 0.995 < and and 
