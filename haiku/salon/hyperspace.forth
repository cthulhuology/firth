: x0 x 0.5 - ;
: y0 y 0.5 - ;
: r0 x0 dup * y0 dup * + sqrt ;
: a0 y0 x0 atan2 ;
a0 t + sin abs
a0 t - cos abs 
r0 t + tan abs
r0 t - tan abs
 





