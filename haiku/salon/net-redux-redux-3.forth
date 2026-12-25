: e .6 ;
: x x .5 - ; : y y .5 - ;
: x x 7 * cos ; : y y 7 * sin ;
: lines >r .8 e * + r> * dup
  floor - e < ;
: net >r x r@ floor y r@ lines or
  x y + r@ lines
  x y - r> lines or ;
t sin 3 * 3 + net
