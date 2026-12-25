x y -.5 -.5 z+ t 2 / dup sin swap cos z* t sin 6 * exp 0 z* abs pow tan 4 +

: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

rainbow
