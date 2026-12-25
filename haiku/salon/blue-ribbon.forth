: z^2 2dup z* ;
: many z^2 z^2 z^2 z^2 ;
x 0.6 - 10 * y 0.3 - 10 *
many 1000000 / sin
dup x swap / sin
