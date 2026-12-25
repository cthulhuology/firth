: r x 0.5 - 6 ** y 0.5 - 4 ** + ;
: a push push y t pop * sin 0.5 ** - y t pop * sin 0.5 * - atan2 ;
: sine r 10 * - 0.5 ** 1 swap - ;
1 1.1 a sine sine
2.8 1.7 a sine sine
2.8 1.6 a sine sine
