\ {{ Add a wave by DarkstarAG
: x x ;
( : y x .5 - t cos y .5 * cos 2 / 1 + - * ; )
: y x t 3 / 1.57 4 / mod - 30 * 1 cos * cos 40 / y + ;
\ }} Add a wave

: n 5 ; \ number of spikes
: alpha pi 10 / ; \ half of spike angle
: x0 0.5 ;
: y0 0.5 ;
: r0 0.24 ;
: theta x x0 - y y0 - atan2 pi + ;
: r x x0 - dup * y y0 - dup * + sqrt ;
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ;

: ^2 dup * ;
: circle ( x y r - ) >r
y - ^2 >r x - ^2 r> + sqrt r> < ;


0.5 0.5 0.375 circle 
0.5 0.5 0.37 circle -
0.5 0.5 0.362 circle 
0.5 0.5 0.331 circle - or
0.5 0.5 0.324 circle 
0.5 0.5 0.32 circle - or
0.5 0.5 0.315 circle +
b r > 0
