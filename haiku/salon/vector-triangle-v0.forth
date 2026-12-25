: rotate dup sin swap cos z* ;
: tri ( x y - f ) 2dup 0 >= swap 0 >= and -rot + 1 <= and ;
( triangle [0,0]-[1,0]-[k,1] )

x -.5 -.5 y z+ 2 0 z* t rotate tri

