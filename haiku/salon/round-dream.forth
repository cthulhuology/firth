: k 2 * 1 mod ;
: neg negate ;
: a + 5 * 1 mod ;
: x' x y a ;
: y' x y neg a ;
: x'' x neg y a ;
: y'' x neg y neg a ;
x' y' * k k k
x'' y'' * k k k * 2 *
