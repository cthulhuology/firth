: y x t 4 / 10.2 3 / mod - 15 * 0.15 cos * cos 50 / y + 0.005 + ;
: n 30 ; \ number of spikes
: alpha pi 10 / ; \ half of spike angle
: x0 0.3 ;
: y0 0.7 ; 
: r0 0.15 ; 
: theta x x0 - y y0 - atan2 pi + ; 
: r x x0 - dup * y y0 - dup * + sqrt ; 
: beta theta pi n / 5 * mod pi n / - abs ; 
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; 
x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 
\ 太陽
b r > r 0.1 > and r 0.09 < or 
x 0.5 < y 0.5 > y 0.995 < and and 
