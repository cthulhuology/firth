: y x t 1 / 30 mod - 10 * 0.25 sin * sin 10 / y + ;
: n 12 ; \ number of spikes
: alpha pi 30 / ;  
: x0 t sin 3 / 0.5 + ; 
: y0 0.75 ;
: r0 t 23 / 1 5 / mod 1 30 / + ; 
: theta x x0 - y y0 - atan2 pi + ; 
: r x x0 - dup * y y0 - dup * + sqrt ; 
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; 


x 0.5 > y 0.5 > y 1 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 
\ 
b r > r 0.1 > and r 0.09 < or 
   \ 綠
t sin 0.5 / 0.5 + \ 藍
