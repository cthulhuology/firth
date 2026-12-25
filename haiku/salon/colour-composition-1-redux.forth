\ 彩色轉盤

: n 3.5 t 5 / sin .8 * - ;
: x x .5 - n * ; : y y .5 - n * ;
: r x dup * y dup * + sqrt ;
: a y x atan2 t 60 / + ;

r a cos * r a sin * 2dup z*
dup >r over -6 r> -
2dup ** rot / .2 -

>r rot r@ * rot r@ * rot r> *

n r - n ** r n 2 / < *
