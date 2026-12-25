: ' .3 - 25 * ;
: '' .7 - 25 * ;
: sq dup * ;
: ^ ' t pi * .7 * sin sq -.5 * exp * ;
: ^' '' t 5 - abs pi * .7 * sin sq -.5 * exp * ;
: heart x ^ sq y ^ 4 * 2.5 1 - + 3 / x ^ sqrt - sq + 15 - ;
: heart2 x ^' sq y ^' 4 * negate 2.5 1 - + 3 / x ^' sqrt - sq + 15 - ;
: ish heart  0.0000001 < ;
: noh heart 0.0000001 >= ;
: ish2 heart2 0.0000001 < ;
: noh2 heart2 0.0000001 >= ;
noh  -3 heart * exp * ish /
noh2 -3 heart2 * exp * ish2 /
y x dup sin swap sin z+
