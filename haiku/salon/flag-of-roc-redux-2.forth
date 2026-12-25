( : y x .5 - t cos y .5 * cos 2 /   1 + - * ; )
: y x t 5 / 1.57 4 / mod - 30 *  1 cos * cos 40: / y + ;

: x x -.25 t 3.9 / .5 mod + cos  2  * * ; : y y 2 * 1 - ;
: n 12 ; \ number of spikes 
: alpha pi 12  / ; \ half of spike angle
: x0 0.5 ;
: y0 0.5 ;
: r0 .3 ;
: theta x x0 - y y0 - atan2  pi + t 2 / + ;
: r x x0 - dup * y y0 - dup * + sqrt   ;
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin  * alpha cos beta sin * beta cos alpha sin * + / ;
b r > r .17 > and r .13 < or >r
r@ x 1 > or y 0 < or y 1 - 2 / .3 + + \ red
r> \ green
y 0 > x 1 < and \ blue
