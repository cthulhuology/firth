: center 2 * 1 - ;
: xc x center ;
: yc y center ;
: r xc 2 ** yc 2 ** + sqrt ;
: s r * t 3 * - ;
1 s 1.0139 * pi 9 / + cos
2 s 0.8143 * cos
14 s 1.9101 * pi + cos dup
