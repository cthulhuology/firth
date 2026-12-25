: y x t 2 / 10.2 3 / mod - 9 * 0.23 cos * cos 60 / y + 0.005 + ;
: x x 2 * ; 
: y y 2 * 1 - ;
: n 12 ; \ number of spikes 
: alpha pi 12 /  ; \ half of spike angle
: x0 0.5  ;
: y0 0.5 ;
: r0 0.3 ;
: theta x x0 - y y0 - atan2 pi + ;
: r x x0 - dup * y y0 - dup * + sqrt   ;
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ;
b r > r .19 > and r .14 < or >r
r@ x 1 > or y 0 < or \ red
r>  \ green
y 0 > x 1 < and \ blue 
