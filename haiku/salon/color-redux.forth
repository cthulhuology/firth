: x0 t    cos 5 + 10 / ;
: y0 t     cos 5 + 10 / ;
: a x  x0 - y  y0 - atan2 ;
a tan t  sin * x + dup x0  / *  x0 * x + 
dup t  cos * x - dup y0 / *  y0 * x 1 - +
dup t sin *  dup *  1 y - +
