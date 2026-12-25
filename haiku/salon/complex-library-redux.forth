( basic operations on a complex numbers )

: z x .7 - y .3 - ; ( a complex number stored as a pair of numbers )

: z- swap -rot - push - pop ; ( difference between two complex numbers )
: z1/ over dup * over dup * + rot over / -rot / ; ( 1 divided by a complex number )
: zmodule ( module of a complex number ) dup * swap dup * + sqrt ;
: zarg ( arg of a complex number ) swap atan2 ;
: e^ ( e raised to a complex power ) over exp over cos * -rot sin swap exp * ;
: zln ( logarithm of a complex number ) 2dup zmodule log -rot zarg ;
: z^ ( complex number raised to a complex power ) push push zln pop pop z* e^ ;

: a 3 1.4 ;
: b 1 -1 ;
: c -2 t 2 / sin 3 * 1 + ;
: d 0 1 ;

a z z* b z+
c z z* d z+ c z^
z1/ e^
z* zln

2dup zmodule 8 /
swap
