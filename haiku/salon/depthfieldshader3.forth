: scale     ( x y z sx sy sz - x' y' z' ) ;
: translate ( x y z dx dy dz - x' y' z' ) >r rot >r z+ r> r> + ;
: rotate    ( x y a - x' y' ) dup push sin pop cos z* ;
: rotatex   ( x y z alpha - x= y' z' ) rotate ;
: rotatey   ( x y z alpha - x' y= z' ) rot >r rotate r> swap ;
: rotatez   ( x y z alpha - x' y' z= ) swap >r rotate r> ;
: x x .5 - ;
: y y .5 - ;
: n 1 + 2 / ;
: f ( - ) x y 0 cos * + 25 * sin x 0 cos * y - 25 * sin * ;
: depth
 x y f
( 2 2 2 scale )
 t sin 2 * t cos 2 * .5 translate
 t cos rotatex
 t cos rotatey
 t sin rotatez
;
depth
