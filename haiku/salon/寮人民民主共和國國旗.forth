: y x t 2 / 10.2 3 / mod - 15 * 0.20 cos * cos 180 / y + 0.005 + ;
: x0 0.5 ; 
: y0 0.5 ; 
: r x x0 - dup * y y0 - dup * + 5 / sqrt  ; ( 半徑 )
y 0 > y 0.25 < and y 0.75 > y 1 < and or b r > r 0.1 > and r 0.09 < or or
0
b r > r 0.1 > and r 0.09 < or or 
y 0.25 > y 0.75 < and 
y 0.025 > y 0.975 < and
