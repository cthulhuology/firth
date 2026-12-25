: x x .5 - ; : y y .4 - ;
: sine push t sin x sqrt y sqrt / 20 *  + sin dup * y r@ / sin 100 * x * sin * pop * + sin y .5 - 2 * - sqrt 1 swap - ;
1 t * 3 sine
2 t * 2 sine
3 t * 1 sine
y .4 + 2 * dup *
