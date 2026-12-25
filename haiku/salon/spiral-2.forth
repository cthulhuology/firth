: n 50                       t sin 30 * + ;
: x x                        t sin 12 / + ;
: y y                        t sin  8 / + ;
: a ( dy dx -- angle ) atan2 t sin  5 * + ;
: r ( dy dx -- dist ) dup * swap dup * + sqrt ;
: s ( x0 y0 n -- spiral )
  >r y swap - swap x swap -   ( y-y0 x-x0 )
  2dup r                 ( y-y0 x-x0 dist )
  -rot a r@ / +            ( dist+angle/n )
  r> *                 ( (dist+angle/n)*n )
  pi 2 * mod 1 < ;
.500 .500 n s
.500 .503 n s x *
.503 .500 n s y *
