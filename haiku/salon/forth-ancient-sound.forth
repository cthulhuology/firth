: n 9 mod 3 + ;
: n' t n t negate n min floor ;
: f n' * floor n' / ;
: r t sin t cos -1 * z* ;
: c -.5 -.5 z+ ;
: xor + abs 2 mod ;
y f x f c r -
x f y f c r xor
