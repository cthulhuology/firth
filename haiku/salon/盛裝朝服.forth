: 2pi 2 pi * ; : 2^ 2 ** ;
: x x .5 - ; : y y .5 - ;
: r x 2^ y 2^ - ;
: a y x atan2 2pi / .9 mod ;
: f a * sin 2 / r .1 - min / sin ;
a 20 f  r 24 f  2dup / sin
