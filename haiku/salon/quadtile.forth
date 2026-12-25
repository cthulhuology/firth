: square dup * ;
: dist abs swap abs + sqrt ;
: 2dup over over ;
: spiral 0.5 - swap 0.5 - 2dup dist
push atan2 0.01 * pop +
100 * sin ;
x y spiral x 0.5 < and
x y spiral y 0.5 > and
x y spiral
