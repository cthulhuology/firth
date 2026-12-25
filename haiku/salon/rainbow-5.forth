: s dup * ;
: a x y 10 * 2 t * + sin 0.1 2 t * sin * * + ; 
: b dup a < swap 0.15 + a > * ;
0.5 b 0.6 b 0.4 b
