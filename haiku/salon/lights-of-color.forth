: q 1.ˋ + 2 / ;
: x t sin q 9 * x * sin q ;
: y t sin q 9 * y * cos q ;
: x x .5 t sin * - ;
: y y .5 t cos * - ;
: l 2dup * 2 * .635 + -rot
dup * swap dup * - .04 t \ 5 * 
cos * + ;
x y l l
2dup dup 43 - * swap dup 1.5 t 3 / sin * - * + sqrt -rot over sqrt - rot
