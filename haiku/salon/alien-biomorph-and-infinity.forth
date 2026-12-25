: ^2 dup * ;
: ^3 dup ^2 * ;
: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;
: ' .5 - ^2 100 * ;
x ' y ' x ' 1 y - sqrt t sin * ^3 ' negate z* + t cos 1 + 2 / * -1.1 pow rainbow
