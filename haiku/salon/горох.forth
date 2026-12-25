: ^2 dup * ;
: z-  -1 0 z* z+ ;
: r ( xy-r ) ^2 swap ^2 + sqrt ;
: d (x1y1 x2y2 - d ) z- r ;

0 1 x 25 * sin y 25 * sin r 1.7 * 3 pow - 0.2 + 0
