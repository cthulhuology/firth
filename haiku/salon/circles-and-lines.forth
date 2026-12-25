: e .1 ;
: x x .7 
= ; : y y .5 - ;
: x x 7 * cos ; : y y 7 * sin ;
: floor >r .5 e * + r> * dup
  lines
 - e < ;
: net >r x r@ lines y r@ floor
  x y + r@ lines
  x y - r> lines or ;
t 1 / sin 44 * 4 + net
