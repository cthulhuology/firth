: x2 x .5 - ;
: y2 y .5 - ;
: sqr dup * ;
: t2 t 20 mod .7 * 3 pow ;
: r x2 sqr y2 sqr + sqrt ;
: a y2 x2 atan2 ;
: a2 a r t2 10 * * + ;
a2 cos r * 0 >
dup dup
