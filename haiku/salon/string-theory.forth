: r x 0.5 - 2 ** y 0.5 - 2 ** + 5 * ;
: a x 10 - y 10 - atan2 ;
: sine push a * t sin 2 ** 20 * pop * + sin r 0.5 - 5 * - 0.5 ** 1 swap - ;
5 x sine
7 y sine
9 x y + 2 / sine
