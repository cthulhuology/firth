: ^2 dup * ;
: ^3 dup dup * * ;
: xy' x y -.5 -.5 z+ 100 0 z* ;
xy' ^2 swap ^2 + 1 - .33 ** t 10 * * tan log ^2 -.3 +
