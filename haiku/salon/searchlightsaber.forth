: x x 2 * ;

: norm 1 + 0.5 * ;
: ang t sin 5 * ;
: angoff t + sin 5 * ;

t 1.2 * x y ang * + + tan cos norm
t x y 1 angoff * + + tan cos norm
t 1.1 * x -1 angoff * y - + tan cos norm
