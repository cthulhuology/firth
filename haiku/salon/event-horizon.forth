: r x 0.5 - 2 ** y 0.5 - 2 ** + sqrt ;
: a x 0.5 - y 0.5 - atan2 ;
: sine push a * t 10 * pop * + sin r 0.5 - 4 * - 0.5 ** 1 swap - ;
3 x sine
5 y sine
7 x y + 2 / sine
