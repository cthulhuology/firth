: k 2 * 1 mod ;
: neg negate ;
: inv neg 1 + ;
: a + 5 * 1 mod ;
: x' x y a ;
: y' x y neg a ;
: o x neg y a neg 1 + ;
: o' x y a neg 1 + ;
x' y' * k k
x' inv y' inv * k k  
o' o * k k
o' inv o inv *  k k 12 * 
