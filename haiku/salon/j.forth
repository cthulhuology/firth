: c -1 t sin 0.3 * ;
: i 2dup z* c z+ ;
: n 3.6 * 1.8 - ;
: i4 i i i i ;
: clamp min max ;
x n y n i4 i4 i4 i4 0.25 pow
