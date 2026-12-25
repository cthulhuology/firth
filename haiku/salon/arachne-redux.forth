: x x .5 - ; : y y .5 - ; : t t 3 / ;
: r x 1.7 ** y 1.5 ** + sqrt ; : a x y atan2 ;
: sine ( p q -- )                                  push
  ( p ) t * t sin
         a r / sqrt 8 * + sin
         r     r@ 
  ( q ) / sin 200 * r sqrt * sin *            pop
  ( q ) * + sin r .5 - 6 * - sqrt 1 swap - ;
1.71 8.11 sine   1.83 2.34 sine   1.91 1.17 sine
