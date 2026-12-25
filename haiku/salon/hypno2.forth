: x x .5 - 2 * ;
: y y .5 - 2 * ;
: f >r r@ dup * r> dup * 1 + / ; 
: r x f y f + sqrt 1 swap - 15 * + sin 1 + 2 / ;
1 t * r 3 t * r 5 t * r
