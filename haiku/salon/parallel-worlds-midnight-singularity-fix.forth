: a .5 - ;
: xy x y * ;
: mirror
  x a y a 10 * * ;

xy dup t t 20000 + max * tan
swap dup mirror
