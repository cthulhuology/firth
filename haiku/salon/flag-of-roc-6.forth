
 : y x t 5 / 25 mod - 10 * 0.25 cos * cos 15 / y + ;
: n 12 ; \ number of spikes
: alpha pi 10 / ; \ half of spike angle
: x0 0.25 ; 
: y0 0.75 ; 
: r0 0.15 ;
: theta x x0 - y y0 - atan2 pi + ; 
: r x x0 - dup * y y0 - dup * + sqrt ; 
: beta theta pi n / 2 * mod pi n / - abs ; 
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; 

x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or
\ sum + red
b r > r 0.1 > and r 0.09 < or \ green
x 0.5 < y 0.5 > y 0.995 < and and \ blue
