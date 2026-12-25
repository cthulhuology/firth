( see http://mathworld.wolfram.com/SwastikaCurve.html )
: ^2 dup * ;
: x x .5 - 5 * ;
: y y .5 - 5 * ;
: rollettcurve y ^2 ^2 x ^2 ^2 - x y * - ;
: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

rollettcurve t 1.5 * sin 14 * - abs t 3 / cos pow rainbow
