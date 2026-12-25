: time t y 10 * floor 4 / + ;

: l
dup y > swap y 0.09 + < *
x 0.5 - 2.6 * time sin - 5 * 2 pow
1.2 swap - dup 0 > *
*
time pi 2 / + sin 1.2 + 2.5 / *
;

0.1 l
0.2 l +
0.3 l +
0.4 l +
0.5 l +
0.6 l +
0.7 l +
0.8 l +
0.9 l +
1.0 l +

dup dup
