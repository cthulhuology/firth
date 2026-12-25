: y x t 2 / 10.2 3 / mod - 5 * 0.15 cos * cos 50 / y + 0.005 + ;  
: n 14 ;  
: alpha pi 10 / ;  
: x0 0.25 ; 
: y0 0.75 ;  
: r0 0.20 ;  
: theta x x0 - y y0 - atan2 pi + ;  
: r x x0 - dup * y y0 - dup * + sqrt ; 
: beta theta pi n / 2 * mod pi n / - abs ; 
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ;  

x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 
b r > r 0.1 > and r 0.09 < or 
x 0.5 < y 0.5 > y 0.990 < and and 
