: d dup ;
: m 1 min ;
: f d floor - ;
: c cos abs ;
: j t 4 + 2 * x 8 * floor 8 / + 4 * c 2 / t 4 + 2 / c 4 ** * - ;
: a 1 x x 8 * floor 0.9 + 8 / - d * y ;
: b - d * + sqrt 20 * 8 ** ;
: p x t 4 + pi / f 1 * - 0.2 + ;
: v t 3 + pi 1 * / f ;
a j 0.5 b -
v d 0.5 < * 4 * m *
1 p d * y 0.5 - d * + 36 * 30 ** m -
y 0.5 - p atan2 abs t 20 * c 1.7 * - 14 * m * 0 max
a 0.5 b - 0 max d p 3 * < * +
p d * y 0.56 b m *
v 0.5 >= *
+ d 1.5
