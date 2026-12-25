: y y .5 t 2 * sin 2 / .5 + * - ;
: x x .5 t 2 * cos 2 / .5 + * - ;
: r x x * y y * + sqrt ;
: r dup push swap r + * t .15 * + sin pop x x * t .15 * + * cos + dup round - ;
10 10 50 r 1 r z* 4 r
