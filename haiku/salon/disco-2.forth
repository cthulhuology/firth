: f ( -- n ) 0.4 t * ;
: x' ( -- x' ) f cos x * f sin y * - ;
: y' ( -- y' ) f cos y * f sin x * + ;
: p ( f_x f_y -- c )
  x' * sin 1 + 2 /
  swap
  y' * sin 1 + 2 /
  *
  ;
: sqr dup * ;
x' sqr 100 * y' sqr 100 * p
y' 100 * x' p
x' y' 100 * p
