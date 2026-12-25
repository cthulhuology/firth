( PLAY MUSIC ON ! )
: # ( n freq - d|<none> )
100 / swap t 1 / 1 mod 32 * floor = * + ;

0
00 70 # 01 70 # 02 90 #
03 90 # 04 100 # 05 100 #
06 70 # 07 84 # 08 70 #

09 70 # 10 95 # 11 95 #
12 70 # 13 70 # 14 80 #
15 80 #

16 60 # 17 60 # 18 60 #
19 90 # 20 100 # 21 95 #
22 95 # 23 90 # 24 100 #

25 70 # 26 65 # 27 65 #
28 70 # 29 60 # 30 60 #
31 00 # 

: c push negate swap negate y x z+ dup * swap dup * + pop dup * < ;
: l push -rot negate swap negate y x z+ 2dup dup * swap dup * + pop dup * < push atan2 - abs 0.05 < pop * ;
: p dup rot dup sin swap cos rot * -rot * rot + -rot + swap ;
: a t 3 * sin ;
: b a 1.1 * ;
: m x 10 * + + sin 1 over dup * - sqrt atan2 swap / y 0.6 - > ;
0.5 0.7 -1.57 0.3 l
0.5 0.4 -1.57 a + 0.15 l +
0.5 0.4 -1.57 a + 0.15 p -2 b + 0.2 l +
0.5 0.4 -1.57 a - 0.15 l +
0.5 0.4 -1.57 a - 0.15 p -2 b - 0.2 l +
0.5 0.6 -1.57 a + 0.1 l +
0.5 0.6 -1.57 a + 0.1 p -0.5 b + 0.1 l +
0.5 0.6 -1.57 a - 0.1 l +
0.5 0.6 -1.57 a - 0.1 p -0.5 b - 0.1 l +
0.5 0.7 0.05 c + 
dup 0 swap
15 1 t 2 / m 20 3 t m +
25 0 t 4 / m 35 4 t 4 / m + +
y 0.2 > *
+
