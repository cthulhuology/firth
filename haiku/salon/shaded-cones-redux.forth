( breden ... )
: scaled 4 * 1 mod .5 -  ;
: x x .5 - scaled ;
: y y .5 - scaled ;
: ^2 dup * ;
: r ( x y - r ) over over negate z* + sqrt ;
: z 1 x y r - ;
: trans ( x y - x' y ' ) t cos t sin z* ;
: zxy ( x y - r ) trans swap .5 -.5 z+ atan2 3.14 * 4 * sin 1 + 2 / ;

: shade x y atan2 t sin + cos 1 + 2 / ;

: d 0.01 + ;
: z00 x y zxy ;
: zd0 x d y zxy ;
: z0d x y d zxy ;
: zdd x d y d zxy ;

: normal
z00 zd0 - 
zd0 zdd - *
zdd z0d - *
z0d z00 - * 1e8 * t cos * ;

: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

x y zxy shade 2 / normal * *

: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

1e3 / t sin + rainbow
