( greetings to AS's Software Inc. )

: z1/ over dup * over dup * + rot over / -rot / ;
: z x .5 - y .5 - ;
: zmodule dup * swap dup * + sqrt ;

: a 2.3 1 ;
: b t sin 4 * -3 ;
: c -2 3 ;

a z z z* z* b z+
c z z*
z1/ z*

4 / abs swap 4 / abs

2dup zmodule

( color correction )
over + 2 / swap
t 2 * sin 1.5 + *
.9 min
