( Geometry )

: ^2 dup * ;
: n 1 + 2 / ;

( make space x y in [-1,+1] )
: x x .5 - 2 * ;
: y y .5 - 2 * ;

( radius )
: r ( x y - r ) ^2 swap ^2 + sqrt ;

( circle )
: c ( x y r - k )
>r x y z+ r
r> < ;

( ellipse )
: e ( x y xr yr - k )
swap >r >r x y z+
r> / r> swap >r / r> r 1 <
;

t 2 * sin t 3 * cos t 0.3 mod c

t sin t cos
t 0.3 + sin n t 0.5 + cos n e
