\ Rotation Prefix
: x x .5 - ;
: y y .5 - ;
: a x y atan2 ;
: r x 2 ** y 2 ** + sqrt ;
: x a t - sin r * ;
: y a t - cos r * ;
: x x .5 + ;
: y y .5 + ;
x 9.4 * sin
y 9.4 * sin
t 4 * sin
* *
dup t 2 * sin *
dup t 3 * sin *
