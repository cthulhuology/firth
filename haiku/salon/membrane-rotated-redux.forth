: square dup * ;
: 2dup over over ;
: len square swap square + sqrt ;
: r ( x y - x' y' ) t sin t cos negate z* ;
: spiral x - swap y - 
          r 2dup len push atan2 pop + 10 * tan ;
0.2 0.2 spiral
0.7 0.3 spiral
0.4 0.6 spiral * *
dup x *
0.5 x - 0.3 y - + 0.95 * 
