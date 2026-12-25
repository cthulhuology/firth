( BATMAN CODE )
: rotate ( x y a - x' y' ) dup push sin pop cos z* ;
: xy x y -0.5 -0.5 z+ t 0.8 * sin 2 / 1.57 + rotate 0.5 0.5 t sin 4 / 0 z+ z+ ;
: x xy drop ;
: y xy swap drop ;

: sqr dup * ;
: /x/ ( f l u - [l<x && x<=u]*f ) x >= push x < pop and and ;
: /y/ ( f l u - [l<y && y<=u]*f ) y >= push y < pop and and ;
: k 0.003 ;
: kurve - abs k < ;
: par1-l x sqrt 3 / y 0.5 - kurve ;
: par1-r 1 x - sqrt 3 / y 0.5 - kurve ;
: par2-l 0.4 x - sqr 10 * y 0.59 - kurve ;
: par2-r 0.6 x - sqr 10 * y 0.59 - kurve ;
: head x 0.5 - 1.6 * abs 4 * 0.31 - abs 0.15 - abs y 0.59 - - abs 0.013 < x 0.5 - abs 0.04 > * ;
: head-ln x 0.5 - abs 0.04 > y 0.68 - kurve ; 
: par3 x 0.5 - 1.2 / sqr y 0.372 - 1.2 * kurve ;
: par4 x 0.5 - 20 * sin abs sqrt x 0.5 - sqrt + 8 / y 0.283 - kurve ;

0 0
par1-l 0.0 0.3 /x/
par1-r 0.7 1.0 /x/ or
par2-l 0.3 0.43 /x/ or
par2-r 0.57 0.7 /x/ or
head   0.43 0.57 /x/ or
head-ln or
par3   0.4238 0.51 /y/ or
par4   0.2 0.8 /x/ or
