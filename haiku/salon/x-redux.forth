( Simple transformations )
: rotate ( x y angle - x' y' ) dup push sin pop cos negate z* ;
: tran ( x y dx dy - x' y' ) z+ 
;
: scale ( x y k - x' y' ) dup negate z* ;

y x atan2 x dup * -.7 -.7 tran 5 scale t x + y + rotate
: t t 3 * ;
: x x .5 - .1 t cos * - ; 
: y y .5 - .1 t sin * - ;
1 x x - y y * + .3 ** -
