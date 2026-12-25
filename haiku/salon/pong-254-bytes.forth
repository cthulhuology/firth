: d dup ;
: m 0.4 * 0.5 + - ;
: a * - y - abs 0.1 < x ;
: r t swap / d floor - 1.96 * 0.98 - d 0 > 2 * 1 - * 0.01 + ;
: e 3 r 0.94 * 0.03 + ;
: p 5 r 0.9 * 0.05 + d t 3 * ;
e x - d * 5 r y - d * + sqrt 0.02 <
p sin m e a 0.03 < *
p cos m 1 e - a 0.97 > *
