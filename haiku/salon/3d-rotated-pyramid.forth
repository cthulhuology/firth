: x x .5 - ;
: y y .5 - ;
: rotate ( x y a - x' y' )
dup >r sin r> cos z* ;
x y t rotate atan2 pi / abs

