: x x ;
: y x t 12 / 2 1 / mod - 20 * 1 cos * cos 10 / y + ;
: x x 2 * ; 
: y y 2 * 1 - ;
: n 12 ; 
: alpha pi 12 /  ;
: x0 0.5 ; 
: y0 0.5 ; 
: r0 0.3 ; 
: theta x x0 - y y0 - atan2 pi + ;
: r x x0 - dup * y y0 - dup * + sqrt   ;
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ;
b r > r .19 > and r .14 < or >r
r@ x 1 > or y 0 < or 
r>  
y 0 > x 1 < and 
