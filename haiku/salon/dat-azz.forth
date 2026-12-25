( so crazy ... )
: xy x .5 - y .5 - t 2 * 4 + sin 9 / t 6 * y + sin 5 / z+ ;
: r xy t 3 * sin 3 / t 4 * sin 5 / z+ 2dup negate z* + sqrt ;
: a xy atan2 ;
: r' a abs log 2 / ;

r' r - .12 - abs 12 ** .01 <
