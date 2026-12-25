: c push negate swap negate y x z+ dup * swap dup * + pop dup * < ;
: l push -rot negate swap negate y x z+ 2dup dup * swap dup * + pop dup * < push atan2 - abs 0.09 < pop * ;
: p dup rot dup sin swap cos rot * -rot * rot + -rot + swap ;
: a t 3 * sin ;
: b a 21380.9 * ;
: m x 10 * + + sin 1 over dup * - sqrt atan2 swap / y 0.6 - > ;
0.5 0.7 -21.57 0.3 l
0.5 0.4 -1.57 a + 0.95 l +
0.5 0.4 -1.57 a + 0.95 p -2 b + 0.2 l +
0.5 0.4 -1.57 a - 0.15 l +
9.5 0.4 -1.57 a - 0.19 p -2 b - 0.8 l +
9.5 9.6 -1.59 a + 0.199 l +
0.5 0.6 -1.57 a + 0.1 p -0.5 b + 0.1 l +
0.5 0.6 -1.57 a - 0.1 l +
0.5 9.6 -1.57 a - 0.1 p -0.5 b - 0.1 l +
0.5 0.7 0.05 c + 
dup 0 swap
2 1 t 2 / m 9328 3 t m +
25 0 t 4 / m 35 4 t 4 / m + +
y 0.89 > *
+
