: n 2 ;  : c 1 mod .5 - ;  : d n * ;
: x x d ;  : ix x floor ;  : x x c ;
: y y d ;  : iy y floor ;  : y y c ;  : | iy n * ix + = * ;
: λ x x * y y * + sqrt ;
  λ .3 <                           0 |
  x abs .050 < y abs .050 < +      3 | +
  x abs .292 < y abs .292 < *      1 |
  x abs .150 < y abs .150 < +      3 | +
  x y - abs .4 < x y + abs .4 < *  2 |
  x abs .250 < y abs .250 < +      3 | +
  λ .48 <
