: ^2 dup * ;
: a y t sin 2 / + x t cos 2 / + atan2 ;
: r x 0.5 - ^2 y 0.5 - ^2 + sqrt ;

: x r a cos * ;
: y r a sin * ;

: in 
.666 mod .333 < 
swap .666 mod .333 < or ;

x y in
x 3 * 1 mod 
y 3 * 1 mod in *
x 9 * 1 mod 
y 9 * 1 mod in *
x 27 * 1 mod 
y 27 * 1 mod in *
