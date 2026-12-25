: x x 0.3 - ;
: y y 0.4 - ;
x y atan2
dup t sin - abs 0.1 - sin  swap
dup t 1.1 * sin - abs 0.2 - sin swap
t 1.3 * sin - abs 0.3 - sin
