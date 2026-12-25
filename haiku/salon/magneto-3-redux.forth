( NVidia 8600 GT, FireFox 28 - WebGL works after reset all settings ! )
: xy' x .5 - dup * y sqrt -.25 -.7 z+ t sin t cos z* ;

: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

xy' atan2 21 * sin 1 + 2 / 3 pow 1 - negate rainbow
