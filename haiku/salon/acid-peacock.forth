: x x 0.5 - ;
: sine push t sin x 0.5 ** y 0.5 ** / 20 *  + sin 2 ** y r@ / sin 100 * x * sin * pop * + sin y 0.5 - 2 * - 0.5 ** 1 swap - ;
1.7 t * 3.1 sine
1.8 t * 2.3 sine
1.9 t * 1.1 sine
