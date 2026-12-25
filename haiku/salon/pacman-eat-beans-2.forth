: n 5 ; : d dup ; : m 1 min ; 
: f d floor - ; : c cos abs ;
: j t x n * floor pi / + 2 * c 2 / t 4 + 2 / c 4 ** * - ;
: a 1 x x n * floor 0.5 + n / - d * y ;
: b - d * + sqrt 50 * 20 pow ;
: p x t 4 + pi / f 1.6 * - 0.2 + ;
: v t 4 + pi 2 * / f ;

.98 p d * y 0.5 - d * + 36 * 20 ** m - y 0.5 - p atan2 abs t 10 * c 0.8 * - 16 * m * 0 max a 0.5 b - 0 max d p 16 * < *
p y 0.58 b m * v 0.4 >= *
\ pacman eating

a j .68 b - v d .4 < * m *
+ \ beans prepared
