( WOW! Shorter rotate!
x1 = xcosa - ysina,
y1 = xsina + ycosa
)

: rotate ( x y a  - x1 y1 ) dup sin swap cos z* ;

: n 1 + 2 / ;

: sword ( k tempo ) >r >r
x t r> dup >r + cos n -
y t r> + sin n -
t 1 mod pi * r> * rotate - abs .1 ** 1 - negate ;

0 2 sword
3 -2 sword
2 2 sword
