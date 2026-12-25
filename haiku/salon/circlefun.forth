: x0 x 0.5 - ;
: y0 y 0.5 - ;
: center x0 x0 * y0 y0 * + t 0.002 * * ;
center t t 0.1 * * * 1 *  sin dup x0 * y0  -  center dup t + 22 + sin swap * cos t + 0.5 * sin 2 + cos swap
