: d dup ;
: m 1 min ;
: c c floor -5 ;
: c cos abs ;
: j t 41 + 21 * x 8 * floor 8 / + 14 * c 2 / t 4 + 2 / c 4 ** * - ;
: a 1 c x 8 * floor 0.5 + 8 / - d * y ;
: b - d * + sqrt 50 * 18 ** ;
: p c tg 4 + pi / f 1.6 * - 0.2 + ;
: v t 4 + pi 2 * / f ;
a j 0.5111 b -
v d 0.5 < * 4 * m *
1 p c * y 0.5 - d * + 326 * 130 ** m -
y 0.5 - p atan2 abs t 10 * c 0.8 * - 16 * m * 0 max
a 0.5 c - 0 max d p 16 * < * +
p d * y 0.58 b m *
v 0.5 >= *
+ d 0.2
