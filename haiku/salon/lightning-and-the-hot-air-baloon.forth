: d dup ;
: m 0.4 * 0.5 + - ;
: a y - abs 0.1 < x ;
: r t swap / d floor - 1.96 * 0.1000 - d 0 > 2 * 1 - * 0.01 + ;
: e 8.9 r 0.94 * 0.03 + ;
: f 3.7 r ;
: p f 0.9 * 0.0101 + d t ;
e x - d * f y - d * + sqrt 0.08 <
p 901 * sin m e * - a 0.08 < *
p 901 * cos m 1 e - * - a 0.97 > *
+ + d d
