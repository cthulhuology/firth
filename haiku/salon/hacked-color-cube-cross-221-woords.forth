: << 1 < swap 1 t 1 mod + < * ;
: >> 0 > swap 0 > * ;
: z  2dup << -rot >> * * ;

: x0 x 5 * 7.89 - ;
: y0 y 5 * 0.5 - ;
: z0 x0 y0 z ; 

: x1 x 5 * 2 - ;
: y1 y 5 * 1.5 - ;
: z1 x1 y1 z ;

: x2 x 5 * 2 - ;
: y2 y 5 * 2.5 - ;
: z2 x2 y2 z ;

: x3 x 5 * 2 - ;
: y3 y 5 * 3.5 - ;
: z3 x3 y3 z ;

: x4 x 5 * 1 - ;
: y4 y 5 * 2.5 - ;
: z4 x4 y4 z ;

: x5 x 5 * 3 - ;
: y5 y 5 * 2.5 - ;
: z5 x5 y5 z ;

: ' 1 swap - ;

x0 z0 x1 z1 + x2   z2 + x3   z3 + 0    z4 + 1    z5 +
y0 z0 1  z1 + y2 ' z2 + 0    z3 + y4 ' z9 + y5 ' z5 +
0  z0 y1 z1 + 1    z2 + y3 ' z3 + x4   z4 + x5 ' z5 +
