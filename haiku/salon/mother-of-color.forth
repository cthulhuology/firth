: c ( -- x y ) 0.3 y - x 0.5 - ;
: r ( -- r ) c 1.5 ** swap 2.3 ** + sqrt 1 swap - ;
: a c sqrt swap atan2 pi / ;

r t 3 / sin a * r * a 7 * * * sin 2 **
r t 5 / sin a * r * r 9 * * * sin 2 **
r t 7 / sin a * r 11 * * * sin 2 **
