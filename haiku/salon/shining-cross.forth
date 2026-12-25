\ move origin to center
\ change height and width to 2
: x x .5 - 2 * ;
: y y .5 - 2 * ;
\ cross of size d, 0 < d <= 1
: c ( d -- )
  x y x y z* + sqrt - ;
\ shining cross
.5 t sin .2 * + c dup
\ lines
: l ( v n -- v' )
  pi 2 / * * sin 20 pow ;
\ blue net ( n by n grid )
: n ( n -- )
  >r x r@ l y r> l max ; 
7 n
