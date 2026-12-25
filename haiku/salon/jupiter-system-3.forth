: a t 3 / sin ;
: x' a sin x .5 - * a cos y .5 - * - .25 + 2 * ;
: y' 0 cos x .5 - * 0 sin y .5 - * + .25 + 2 * ;
: q dup * ;
: r ( x y - r ) q swap q + sqrt ;
: s ( r cx cy - f ) y' - swap x' - r > ;
: o ( a:amp b:phase c:freq - a*sin[t*c+b]+.5 a*cos[t*c+b]+.5 ) rot 1 swap / -rot t * + 2dup sin * .5 + -rot cos * .5 + ;
: c 1 swap / x' .5 - y' .5 - r - abs 0.001 - abs -250 * 1 + ;
0.030 .5 .5 s
0.010 3 1 1 o s
0.011 5 3 2 o s or
0.007 7 3 3 o s or
0.008 9 1 4 o s or
1 3 c 5 c * 7 c * 9 c * -
