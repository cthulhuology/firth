: x x .5 - 2 * t sin .5 * + ;
: y y .5 - 2 * t cos .5 * + ;
: square ( n -- n ) dup * ;
: d ( x y -- d ) y - square swap x - square + sqrt ;
1.4 0 0 d -
0 0 d 1 < +
0.3 0.2 d .2 > *
-0.3 0.2 d .2 > *
0 -0.3 d .3 > *
dup .5 *
