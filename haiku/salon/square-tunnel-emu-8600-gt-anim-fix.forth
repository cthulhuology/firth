( 8800 GT - emulate fail of log x )
( This code works on new GPUs )
( Hi! prev version on new GPU not animated, but on old GPU is animated )
: ** over 0 > 1e-6 + rot swap / swap 1e-2 + ** ;

: fix ( abs 1e-30 + ) ;
0 
5 
x .5 - fix 20 ** y .5 - fix 20 ** +  fix .05 ** 
dup -rot 
/ 
t dup floor - pi * 2 * 
+ sin 
( abs ( <== FIX )
over 9 * fix 4 ** ** 
swap .1 max .1 - * 5 * 1 min 
.9
