( based on my complex library )
: z1/ ( 1 divided by a complex number ) over dup * over dup * + rot over / -rot / ;
: zmodule ( module of a complex number ) dup * swap dup * + sqrt ;
: zarg ( arg of a complex number ) swap atan2 ;
: e^ ( e raised to a complex power ) over exp over cos * -rot sin swap exp * ;
: zln ( logarithm of a complex number ) 2dup zmodule log -rot zarg ;
: z^ ( complex number raised to a complex power ) push push zln pop pop z* e^ ;

: a .1 .5 ;
: b -.1 .9 ;
: c -2 t 30 / sin 2 * 1 + ;
: d .6 .5 ;
: f
2dup push push push push
a pop pop z* b z+
c pop pop z* d z+ c z^
z1/ e^
z* zln
;
x 9 / y 9 /
f f f
2dup zmodule swap abs
rot
