\ {{ Add a wave by DarkstarAG
: x x ;
( : y x .5 - t cos y .5 * cos 2 / 1 + - * ; )
: y x t 3 / 1.57 4 / mod - 30 * 1 cos * cos 40 / y + .1 + ;
\ }} Add a wave

: n 6 ; \ number of spikes
: alpha pi 3 / ; \ half of spike angle
: x0 0.5 ;
: y0 0.5 ;
: r0 0.3 ;
: theta x x0 - y y0 - atan2 pi 6 / + ;
: r x x0 - dup * y y0 - dup * + sqrt ;
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ;
b r > push
r@ theta pi -0.166 * < and
r@ theta pi 0.5 * > and
pop theta pi 0.5 * < and
theta pi -0.166 * > and
