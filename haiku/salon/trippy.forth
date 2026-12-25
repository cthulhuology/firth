: xp x .5 - 2 * ;
: yp y .5 - 2 * ;
: r xp dup * yp dup * + sqrt ;

r 20 * t 2 * + pi .6 * + cos
r 20 * t -3 * + pi 1.3 *  + cos
r 20 * t + cos
