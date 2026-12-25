: grid 7 * sin swap 7 * cos * dup * ;
: led 
x 1 + y grid
x y grid x +
x y grid ;
led
+ + t sin - abs
dup 0.3 -
swap dup 0.2 -
swap 0.1 -
led + + t 11 * cos * sin +
