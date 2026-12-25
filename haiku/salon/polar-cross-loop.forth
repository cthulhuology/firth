: a x .5 - y .5 - atan2 ;
: r x .5 - 2 ** y .5 - 2 ** + sqrt 2 * .1 + 2 *
a 4 * t 2 * + sin 4 / +
a 8 * t 3 / + sin 8 / +
a 20 * sin 300 / +
;
: x' a cos r * ;
: y' a sin r * ;
: c x' 2 ** y' 2 ** + 1 - abs .4 ** 1.2 swap - abs 3 ** ;

c
