\ Rotation Prefix
: x x .5 - ;
: y y .5 - ;
: r x 2 ** y 2 ** + ;
: x a t - sin r * ;
: y a t - sin r * ;
x t + y + pi * 2 * tan 0 >
dup
dup
