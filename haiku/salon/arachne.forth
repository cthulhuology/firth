: r x 0.5 - 1.7 ** y 0.5 - 1.5 ** + sqrt ;
: a x 0.5 - y 0.5 - atan2 ;

: sine push t sin a 0.5 ** r 0.5 ** / 8 *  + sin r r@ / sin 200 * r sqrt * sin * pop * + sin r 0.5 - 2 * - 0.5 ** 1 swap - ;
1.71 t * 8.11 sine
1.83 t * 2.34 sine
1.91 t * 1.17 sine
