: e .3 ;
: x x .3 - ; : y y .6 - ;
: x x 7 * cos ; : y y 7 * sin ;
: lines >r .4 e * + r> * dup
  floor - e < ;
: net >r x r@ lines z r@ floor
  x y + r@ lines
  x y - r> lines or ;
t 2 / sin 5 * 2 + net
