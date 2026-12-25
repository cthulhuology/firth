\ {{ Add a wave by DarkstarAG
: x x t sin 3 / + ;
( : y x .5 - t cos y .5 * cos 2 / 1 + - * ; )
: y x t 3 / 1.57 4 / mod - 30 * 1 cos * cos 40 / y + ;
\ }} Add a wave

: ^2 dup * ;
: ^3 dup ^2 * ;
: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;
: ' .5 - ^2 100 * ;
x ' y ' x ' 1 y - sqrt t 4 / 6.6 + cos 13 * sin * ^3 ' negate z* + t cos 1 + 3 / * -1.1 pow rainbow
