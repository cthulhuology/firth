: x' x 0.5 - 5 * ;
: y' y 0.5 - 5 * ;
: len dup * swap dup * + sqrt ;
: polar x' y' atan2 x' y' len log ;
polar 5 t sin * * + sin 0.01 - abs 0.3 - negate 1.4 * 10 **
