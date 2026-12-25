: o push negate swap negate y x z+ dup * swap dup * + pop dup * < ;
: k push -rot negate swap negate y x z+ 2dup dup * swap dup * + pop dup * < push atan2 - abs 0.1 < pop * ;
: q dup rot dup sin swap cos rot * -rot * rot + -rot + swap ;
: d t 2 * sin ;
: e d 1.2 * ;
: n x 15 * + + sin 1 over dup * - sqrt atan2 swap / y 0.7 - > ;
0.6 0.8 -1.57 0.35 k
0.6 0.5 -1.57 d + 0.2 k +
0.6 0.5 -1.57 d + 0.2 q -2 e + 0.25 k +
0.6 0.5 -1.57 d - 0.2 k +
0.6 0.5 -1.57 d - 0.2 q -2 e - 0.25 k +
0.6 0.7 -1.57 d + 0.15 k +
0.6 0.7 -1.57 d + 0.15 q -0.6 e + 0.15 k +
0.6 0.7 -1.57 d - 0.15 k +
0.6 0.7 -1.57 d - 0.15 q -0.6 e - 0.15 k +
0.6 0.8 0.1 o +
dup 0 swap
18 1 t 2 / n 22 3 t n +
27 0 t 4 / n 33 4 t 4 / n + +
y 0.25 > *
+
