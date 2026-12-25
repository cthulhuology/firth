: y x t 2 / 10.2 8 / mod - 20 * 0.15 cos * cos 50 / y + 0.005 + ;
: n 10 ; 
: alpha pi 9 / ; 
: x0 0.25 ; ( 太陽x座標 )
: y0 0.75 ; ( 太陽x座標 )
: r0 0.15 ; 
: theta x x0 - y y0 - atan2 pi + ; 
: r x x0 - dup * y y0 - dup * + sqrt ; 
: beta theta pi n / 2 * mod pi n / - abs ; 
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; 

x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 
b r > r 0.1 > and r 0.09 < or 
x 0.5 < y 0.5 > y 1 < and and 
