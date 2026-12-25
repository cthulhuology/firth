: scale     ( x y z sx sy sz - x' y' z' ) ;
: translate ( x y z dx dy dz - x' y' z' ) ;
: rotatex   ( x y z alpha - x' y' z' ) ;
: rotatey   ( x y z alpha - x' y' z' ) ;
: rotatez   ( x y z alpha - x' y' z' ) ;
: x x .5 - ;
: y y .5 - ;
: n 1 + 2 / ;
: f ( - ) x y t cos * + 25 * sin x t cos * y - 25 * sin * n ;
: depth f ;
depth dup dup dup
