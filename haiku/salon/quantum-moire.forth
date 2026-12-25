: x x 0.5 - ; : y y 0.5 - ;
: x' push x r@ cos * y pop sin * - ;
: y' push x r@ sin * y pop cos * + ;

: a push push y t pop * sin  - r t pop * cos - * ;

: r t 5 / x' 10 t 10 / sin 1 + 30 * + * sin 2 ** t 5 / y' 10 t 10 / sin 1 + 30 * + * sin 2 ** + sqrt ;

: sine r - abs 1 swap - abs ;

: t' t swap / sin * 0.001 + ;

x 0.00005 5 t' * y 0.00007 5 t' * a sine sine

x 0.00009 5 t' * y 0.00011 5 t' * a sine sine

x 0.00013 5 t' * y 0.00017 5 t' * a sine sine
