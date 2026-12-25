( basic operations on a complex numbers )

: z x .5 - y .5 - ; ( a complex number stored as a pair of numbers )

: z- ( difference between two complex numbers ) swap -rot - push - pop ;
: z1/ ( 1 divided by a complex number ) over dup * over dup * + rot over / -rot / ;
: zmodule ( module of a complex number ) dup * swap dup * + sqrt ;
: zarg ( arg of a complex number ) swap atan2 ;
: e^ ( e raised to a complex power ) over exp over cos * -rot sin swap exp * ;
: zln ( logarithm of a complex number ) 2dup zmodule log -rot zarg ;
: z^ ( complex number raised to a complex power ) push push zln pop pop z* e^ ;

: a 18 1.4 ;
: b 3 -4 ;
: c -2 2.9 ;
: d 1 -1.7 ;

a z z* b z+
c z z* d z+ c z^
z1/ e^
z* zln
abs swap abs 3 /
2dup zmodule 3.5 /
swap
