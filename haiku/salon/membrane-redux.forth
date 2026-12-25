: square dup * ;
: 2dup over over ;
: len square swap square + sqrt ;
: spiral x - swap y - 
          2dup len push atan2 pop + 10 * tan ;
0.2 t spiral
0.7 0.3 spiral
0.4 t 0,5 * spiral * *
dup x *
0.5 x - 0.3 y - + 0.95 * 
