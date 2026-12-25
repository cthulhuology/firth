: rand random 0.5 - t sin * ;
: x0 x 0.5 - 4 * rand + ;
: y0 y 0.5 - 4 * rand + ;
: r 4.5 ;
: dist x0 r ** y0 r ** + 1 r / ** ;

dist 1 < dup dup
