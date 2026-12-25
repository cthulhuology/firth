: x x 0.5 - ;
: y y 0.5 - ;
: too t sin dup * ;
: tee t 7 * sin dup * ;
too x * tee y * -
too 1 y - * tee x * - sin
tee too - x * y tee * -
