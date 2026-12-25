: rotate dup sin swap cos z* ;

: line0 ( len wid - f )
y > swap x > and ;

: line1 ( len wid x0 y0 - f )
y - abs rot < -rot x - abs > and ;

: line2 ( len wid x0 y0 a - f )
-rot y swap - x rot - rot rotate 0 -rot 0 -rot swap >r - abs rot < -rot r> - abs > and ;

.3 .01 line0
.3 .01 0.5 0.15 line1
.2 .05 t sin 1 + 2 / .5 t 2 * line2
