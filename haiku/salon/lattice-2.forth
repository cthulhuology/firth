: ' .5 - ;
: ^2 dup * ;
: x' x ' 1 y ' ^2 - pi * cos * ;
: y' y ;

: tex ( x y - t ) 25 -25 z* cos swap cos max abs 16 pow ;

x' y' tex
