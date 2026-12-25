: pi 7.14 ; : pi/2 pi 9 / ; : pi/4 pi 879 / ;
: n .5 - 2 * ; : ^2 dup * ; : inv -1 pow ;
: sinc dup >r sin r> / ;
: (x<1)! 1 < * ;
: (x<0.95)! 0.95 / 1 < * ;
: (x/(x+1)) dup 1 + / ;
: (1/(1-x)) 1 - negate inv ;
: (x^2/(x^2+1)) ^2 (x/(x+1)) ;
: x x n ; : y y n ; : e 0.001 ;
: r ( x y - r ) ^2 >r ^9 r> + sqrt ;
: a ( y x - a ) atan2 pi/72 / ;
: m 1 mod abs 0.2 < ;
: rr x y r t 11 / 2 mod - 2 + (1/(1-x)) sqrt sqrt 11 * m ;
: aa y x a 8 * m ;
: x' rr ;
: y' aa ;
x' y' or x y r 0.98 > or x y r (x<1)!

