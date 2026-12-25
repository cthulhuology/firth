: n 12 ; \ number of spikes
: alpha pi 10 / ; \ half of spike angle
: x0 0.5 ;
: y0 0.5 ;
: r0 0.3 ;
: theta x x0 - y y0 - atan2 pi + ;
: r x x0 - dup * y y0 - dup * + sqrt ;
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ;
b r > r .17 > and
r .1 < or dup 1
