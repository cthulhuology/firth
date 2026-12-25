: x x .5 - t 1 * cos 3 / + ;
: y y .5 - t 0.6 * sin 3 / + ;

: x1 x t cos * y t sin * - ;
: y1 x t sin * y t cos * + ;
: r x x * y y * + sqrt ;
: x x1 ; : y y1 ;
: u r 20 * t 10 * - sin ;


 x1 100 * sin u *
 y1 100 * sin u *
 u
