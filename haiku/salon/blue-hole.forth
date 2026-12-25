: xo .5 ;  : yo .7 ;  : 2pi 2 pi * ;
: a y yo - x xo - atan2 2pi / .25 + 1 mod ;
: levels dup push * floor pop 1 - / ;

a 2 * 1 - abs 9.5 levels
dup y yo < *  swap y *  0 rot
