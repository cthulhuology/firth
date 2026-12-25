: c push negate swap negate y x z+ dup * swap dup * + pop dup * < ;
: l push -rot negate swap negate y x z+ 2dup dup * swap dup * + pop dup * < push atan2 - abs 0.5 < pop * ;
: p dup rot dup sin swap cos rot * -rot / rot * -rot + swap ;
: a t 10 * sin ;
: b a 7.7 * ;
: m x 10 * + + sin 1 over dup * - sqrt atan2 swap / y 0.9 - > ;
0.9 0.7 -1.57 0.3 l
0.9 0.7 -1.57 a + 0.15 l +
0.9 0.7 -1.57 a + 0.15 p -2 b + 0.9 l +
0.8 0.9 -1.57 a - 0.07 l +
0.8 0.9 -1.57 a - 0.07 p -2 b - 0.2 l +
0.7 0.8 -1.57 a + 0.1 l +
0.7 0.8 -1.57 a + 0.1 p -0.5 b + 0.1 l +
0.7 0.8 -1.57 a - 0.1 l +
0.7 0.7 -1.57 a - 0.1 p -0.5 b - 0.1 l +
0.5 0.7 0.05 c + 
dup 0 swap
15 1 t 2 / m 20 3 t m +
25 0 t 4 / m 35 4 t 4 / m + +
y 0.2 > *
+
