: square dup * ;
: dist square swap square + sqrt ;
: 2dup over over ;
: spiral 0.5 - swap 0.5 - 2dup dist
push atan2 0.30 * pop +
5000 * sin ;
x y spiral
x y spiral
x y spiral
