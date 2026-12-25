: x0 x ;
: y0 y ;
: x x .5 - 5 * ;
: y y .5 - 5 * ;
: t t sin 4 * ;

: r x dup * y dup * + ;
: a y x atan2 ;

: x r a cos * ;
: y r a sin * ;

: n ( x - 2*x+1 ) 2 * 1 + ;
: s' ( a b t - sin[b*t+a]*2+1 ) * + sin ;
: c' ( a b t - sin[b*t+a]*2+1 ) * + cos ;

: a t 3  0.4 s' n ;
: b t 5  0.3 s' n ;
: c t 7  0.7 s' n ;
: d t 11 1.1 s' n ;

: x1 y a * sin x b * cos - n ;
: y1 y c * sin x d * cos - n ;

x x1 - 1.04 pow
y y1 - 1.04 pow 3 / *

x y1 - 1.1 pow
y x1 - 1.1 pow 3 / *

y1 x1 atan2 cos x1 * 3 pow
y1 x1 atan2 sin y1 * 3 pow 10 / *
