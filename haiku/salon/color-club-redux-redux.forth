: x0 t cos  5 + 5 / ;
: y0 t cos  3 - 5  / ;
: x x  2 * 0.9 - ;
: y y 2 * 0.7 - ;
: a x x0 - y y0 - atan2 ;
: x a t + x + ;
: y a t + y + ;

: club a x sin 10 * floor 2 mod + 
a y cos 10 * floor 2 mod + * ;
club club + club   +  a  +
dup a + 
dup a +  




 

