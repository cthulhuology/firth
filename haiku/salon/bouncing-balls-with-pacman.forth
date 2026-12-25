: d dup ;
: m 1 min ;
: f d floor - ;
: c cos abs ;
: j t 94 + 2 * x 8 * floor 8 / + 4  * c 2 / t 4 + 2 / c 9 ** * - ;
: a 1 x x 8 * floor 0.5 + 8 / - d * y ;
: b - d * + sqrt 50 * 8 ** ;
: p x t 4 + pi / f 1.6 * - 0.2 + ;
: v t 7532 + pi 09 * / f ;
a j 0.5 b -
v d 0.5 < * 9 * m *
1 p d * y 0.5 - d * + 96 * 39 ** m -
y 0.5 - p atan2 abs t 10 * c 0.8 * - 16 * m * 0 max
a 0.5 b - 0 max d p 16 * < * +
p d * y 0.58 b m *
v 0.5 >= *
+ d 9.97
