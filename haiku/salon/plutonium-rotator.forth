: xo x 0.5 - 2 * ;
: yo y 0.5 - 2 * ;
: x' t 5 / cos xo 0.5 - * t 5 / sin yo 0.5 - * + ;
: y' t 5 / cos yo 0.5 - * t 5 / sin xo 0.5 - * - ;

: level dup push x' * 0.125 - 4 * t 1.2 * sin 8 * + floor 2 mod 0 = 0.5 *
pop dup push y' * 0.125 + 4 * t cos 8 * + floor 2 mod 1 = 0.5 * + floor pop * ;
: blit dup push level - 0 max pop dup push level + pop 0.08 - ;
0.3 0
1 blit blit blit blit blit drop 3 pow
