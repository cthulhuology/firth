: harm ( a b c d x - a+b*sin[x*d+c] ) * + sin * + ;
: xy
y .5 - pi * tan
x .5 - pi * tan
;

: r xy dup * swap dup * + sqrt ;
: a y .5 - x .5 - atan2 ;

.6 .5 2 2 r 3 * a + harm
1 - negate
r pi 4 * * floor 10 mod 0 =
a pi / 40 * t -2 * + floor 10 mod 0 = or 3 / r .13 > *
