: x1 x 0.5 - ;
: y1 y 0.5 - ;

: r x1 x1 * y1 y1 * + sqrt ;

: x x1 t cos * y1 t sin * - ;
: y x1 t sin * y1 t cos * + ;

x 100 * sin
y 100 * sin
r 2 * t - 10 * sin
