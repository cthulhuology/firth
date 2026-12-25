: e .03 ;
: x x .5 - ; : y y .5 - ;
: lines >r .5 e * + r> * dup
  floor - e < ;
: net >r x r@ lines y r@ lines or
  x y + r@ lines
  x y - r> lines or ;
t sin 3 * 4 + net
