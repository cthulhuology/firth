: square dup * ;
: dist square swap square + sqrt ;
: 2dup over over ;
: spiral 0.5 - t sin * swap 0.5 - t sin * 2dup dist
push atan2 0.01 * pop +
100 * sin ;
x y spiral t sin *
x y spiral t sin *
x y spiral t sin *
