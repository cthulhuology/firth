: xy x .5 - y .5 - ;
: r xy 2dup negate z* + sqrt ;
: a xy atan2 ;
: r' a log ;

: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

r' r - rainbow
