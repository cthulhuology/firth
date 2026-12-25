\ 幽暗太空
0
\ 繁星點點
x y ** 150 * sin
10 * dup floor -
1000 * 998 - 0 max
+ \ )
: d dup ;
: m 1 min ;
: f d floor - ;
: c cos abs ;
: j t 4 + 2 * x 4 * floor 8 / + 4 * c 2 / t 4 + 2 / c 4 ** * - ;
: a 1 x x 8 * floor 0.5 + 8 / - d * y ;
: b - d * + sqrt 50 * 8 ** ;
: p x t 4 + pi / f 1.5 * - 0.5 +
; 
: v t 10 + pi 5 * / f ;
a j 0.5 b -
v d 0.5 < * 5 * m *
0.5 p d * y 0.5 - d * + 50 * 50 ** m -
y 0.5 - p atan2 abs t 2 * c 1 * - 15 * m * 0.3 max
a 0.5 b - 0 max d p 5 * < * +
+ x 50
