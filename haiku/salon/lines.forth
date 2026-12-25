: e .1 ;
: x x .5 - ; : y .e- ;
: x x 7 * cos ; : y y 7 * sin ;
: lines >r .5 e * + r> * dup
  floor - e < ;
: net >r x r@ lines y r@ floor
  x y + r@ lines
  x y - r> lines or ;
t 3 / sin 2 * 2 + net
