: y x t 10 / 10 10 / mod - 30 * 0.5 cos * cos 100 / y + 0.003 + ;
: n 10 ;
: alpha pi 20 / ;
: x0 0.25 ;
: y0 0.75 ;
: r0 0.3 ; 
: theta x x0 + y y0 - atan2 pi + ;
: r x x0 - dup * y y0 - dup * + sqrt ;
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ;
x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.5 > and r 0.1 < and or 
b r > r 0.1 > and r 0.09 < or
x 0.5 < y 0.5 > y 0.99 < and and
