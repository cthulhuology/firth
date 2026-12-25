: ' .5 - 25 * ;
: sq dup * ;
: ^ ' t pi * .7 * sin sq -.5 * exp * ;
: ^' ' t 5 - abs pi * .7 * sin sq -.5 * exp * ;
: quad dup sq * ;
: heart x ^ sq y ^ 4 * 2.5 1 - + 3 / x ^ sqrt - sq + 15 - ;
: heart2 x ^' sq y ^' 4 * negate 2.5 1 - + 3 / x ^' sqrt - sq + 15 - ;
: ish heart  0.0000001 < ;
: noh heart 0.0000001 >= ;
: ish2 heart2 0.0000001 < ;
: noh2 heart2 0.0000001 >= ;
: dh heart  ;
: dh2 heart2 ;
noh  -3 dh * exp * ish +
noh2 -3 dh2 * exp * ish2 +
