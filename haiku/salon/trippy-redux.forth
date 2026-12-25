: xp x .5 - 2 * ;
: yp y .5 - 2 * ;
: r xp dup * yp dup * + sqrt ;
: a xp yp atan2 ;
r a 20 * + 20 * t 3 * + pi .6 * + cos
0 0 
