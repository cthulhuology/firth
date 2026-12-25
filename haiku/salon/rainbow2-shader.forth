( x y -.5 -.5 z+ t 2 / dup sin swap cos z* t sin 6 * exp 0 z* abs pow tan 4 + )


: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

: rainbow2 ( .f - r g b )
dup 3 * 1 + sin exp .5 - swap
dup 3 * 0 + sin exp .5 - swap
dup 3 * 5 + sin exp .5 - swap drop ;

( x 5 * rainbow )
x 5 * rainbow2
