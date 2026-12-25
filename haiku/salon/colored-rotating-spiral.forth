: square dup * ;
: dist square swap square + sqrt ;
: 2dup over over ;
: spiral 0.5 - swap 0.5 - 2dup dist push atan2 t + 0.01 * pop +
100 * sin ;
x y spiral dup t cos * swap t sin * t sin cos
