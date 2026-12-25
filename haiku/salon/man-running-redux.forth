: c push negate swap negate y x z+ dup * swap dup * + pop dup * < ;
: l push -rot negate swap negate y x z+ 2dup dup * swap dup * + pop dup * < push atan2 - abs 0.05 < pop * ;
: p dup rot dup sin swap cos rot * -rot * rot + -rot + swap ;
: a t 3 * sin ;
: b a 1.1 * ;
: m x 10 * + + sin 1 over dup * - sqrt atan2 swap / y 0.6 - > ;
: 身體 .51 .7 -1.55 .28 l ; 身體
: 左大腿 .49 .42 -1.57 a + .1495 ; 左大腿 l +
: 左小腿 左大腿 p -2 b + .2
; 左小腿 l +
: 左腳 左小腿 p -.5 a + .075
; 左腳   l +
: 右大腿 .5 .4 -1.6 a - .15
; 右大腿 l + \ 右大腿
: 右小腿 右大腿 p -2 b - .2
; 右小腿 l + \ 右小腿
: 右腳 右小腿 p -.5 a - .078
; 右腳   l + \ 右腳
: 左臂 .5 .6 -1.57 a + .12
; 左臂 l +
: 左肘 左臂 p -0.5 b + .12 
; 左肘 l +
: 右臂 .5 .6 -1.57 a - .12
; 右臂 l +
: 右肘 右臂 p -0.5 b - .12 
; 右肘 l +
: 頭 .5 .7 .05 
; 頭 c + 

15 1 t 99 / m 20 3 t m + 25 0 t 99 / m 35 4 t 99 / m + + y .54 > * .1 *
\ +
1 y - 8 ** +

y pi 2 * * sin .5 *

y 2 ** +
: x x .5 - ; : y y .5 - ;
1 x x * y y * + sqrt .5 - - 299 **
