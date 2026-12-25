: x x .5 - 2 * ;
: y y .5 - 2 * ;
: f dup * tan dup * ; 
: r x x * y y * + sqrt 2 * f x * y * + sin 1 + 2 / ;
1 t * r 3 t * r 5 t * r
