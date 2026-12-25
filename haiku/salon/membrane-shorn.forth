: square dup * ;
: 2dup over over ;
: len square swap square + sqrt ;
: spiral x - swap y - 
          2dup len push atan2 pop + 1.7 * tan ;
t 0.2 + 0.2 spiral
0.7 t 0.3 + spiral
t 0.4 / t 0.6 / spiral * * tan
x over /
y over /
