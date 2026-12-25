: x0 t cos  5 + 5 / ;
: y0 t cos  3 - 5  / ;
: a x x0 - y y0 - atan2 ;
: x a t + x + ;
: y a t + y +  ;
: club a x 10 * floor 2.5 mod + 
a y 10 * floor 2 mod + * ;
club club + club   + a  +
dup a + a +
dup a + a + a +




 

