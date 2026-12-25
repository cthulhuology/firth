: x x 2 * 1 - ;  : y y 2 * 1 - ;
: r x 2 ** y 2 ** + .5 ** ;
: a y negate x negate atan2 pi + 2 pi * / ;
: s r * t 3 * - ;
1 s cos
2 s 0.8143 * cos
14 s 1.9101 * cos dup a t - 1 mod *
