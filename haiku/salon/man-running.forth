: c push negate swap negate y x z+ dup * swap dup * + pop dup * < ;
: l push -rot negate swap negate y x z+ 2dup dup * swap dup * + pop dup * < push atan2 - abs 0.05 < pop * ;
: p dup rot dup sin swap cos rot * -rot * rot + -rot + swap ;
: a t 3 * sin ;
: b a 1.1 * ;
: m x 10 * + + sin 1 over dup * - sqrt atan2 swap / y 0.6 - > ;
.51 .7 -1.57 .3 l
.49 .42 -1.57 a + 0.15 l + \ 大腿
.49 .42 -1.57 a + .15 p -2 b + .2 l +
.5 .4 -1.6 a - .15 l + \ 大腿
.5 .4 -1.6 a - .15 p -2 b - .2 l +
0.5 0.6 -1.57 a + 0.1 l +
0.5 0.6 -1.57 a + 0.1 p -0.5 b + 0.1 l +
0.5 0.6 -1.57 a - 0.1 l +
0.5 0.6 -1.57 a - 0.1 p -0.5 b - 0.1 l +
0.5 0.7 0.05 c + 

15 1 t 99 / m 20 3 t m + 25 0 t 99 / m 35 4 t 99 / m + + y .54 > * .1 *
\ +
1 y - 8 ** +

y pi 2 * * sin .5 *

y 2 ** +
: x x .5 - ; : y y .5 - ;
1 x x * y y * + sqrt .5 - - 299 **
