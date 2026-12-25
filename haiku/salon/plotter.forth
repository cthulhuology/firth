( x -- y )
( x -- sin(x*pi + t) )
: f pi * t + sin ; 

: x x .5 - 2 * ;
: y y .5 - 2 * ;

x abs .01 <
y abs .01 < or
x f y - abs .01 <
