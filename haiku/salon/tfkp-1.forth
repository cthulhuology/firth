: z x .5 - y .5 - ; ( complex number )
: z1/ over dup * over dup * + rot over / -rot / ;
: zmodule dup * swap dup * + sqrt ;

: a 2.3  t 2 * sin + 1.4 ;
: b 1 -4  t sin - ;
: c -2 3  t sin + ;
: d 0  t 3 / sin 2 / - 1 ;

( complex function az+b / cz+d )
a z z* b z+
c z z* d z+
z1/ z*

2 / ( i-color correction )

2dup zmodule

4 / ( module color correction )
