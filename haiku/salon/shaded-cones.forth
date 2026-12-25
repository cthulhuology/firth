: x0 x ;
: y0 y ;
: scaled 4 * 1 mod .5 -  ;
: x x .5 - scaled ;
: y y .5 - scaled ;
: ^2 dup * ;
: r ( x y - r ) over over negate z* + sqrt ;
: z 1 x y r - ;
: shade x y atan2 t sin + cos 1 + 2 / ;
z shade 1.1 / 0.1 + *

