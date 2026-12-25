: n 1 + 2 / ;
: x t 10 / x 2 * + sin n ;
: y t 10 / y + cos n ;
: f ( k x t - k' x' ) dup .1 + >r sin 10 * tan * 1 + 2 / r> ;

t x y * y + x log 1 + / sqrt f f f f f f 
t sin x 2 * y sin 10 / + f f f f f f y x * 13 * cos * f f f f f f f f z* 2dup z* 2dup 2dup z* z*
