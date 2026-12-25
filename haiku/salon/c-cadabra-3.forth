: x0 x ;
: y0 y ;
: x x .5 - 15 * ;
: y y .5 - 15 * ;
: t t sin 4 * ;

: r x dup * y dup * + 7 / ;
: a y x atan2 ;

: x r a cos * ;
: y r a sin * ;

: n ( x - 2*x+1 ) 2 * 1 + ;
: s' ( a b t - sin[b*t+a]*2+1 ) * + sin ;
: c' ( a b t - sin[b*t+a]*2+1 ) * + cos ;

: a1 t 3  0.4 s' n ;
: b1 t 5  0.3 s' n ;
: c1 t 7  0.7 s' n ;
: d1 t 11 1.1 s' n ;

: x1 y a1 * sin x b1 * cos - n ;
: y1 y c1 * sin x d1 * cos - n ;

: crop01 ( r - [r in [0,1]] ) dup 1 <= * dup 0 >= * ;

x1 y1 * crop01
r a t + tan * cos n crop01
