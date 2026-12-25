
: a x .5 - y .5 - atan2 ;
: aa x .5 - 2 * 2 ** y .5 - 50 * 2 ** + .3 ** 1 - negate ;
: bb a 6 * t 4 * pi * 2 * + sin 1 + 3 ** ;

( r ) aa bb 1 * *

( g ) bb 5 / aa +


( b ) bb 1 / aa 2 * +
1
- abs 1 + 1 swap /








