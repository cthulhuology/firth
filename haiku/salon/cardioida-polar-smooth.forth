: a x .5 - y .5 - atan2 ;
: r x .5 - 2 ** y .5 - 2 ** + sqrt 1 * .1 + 2 *
a 1 * t 2 * + sin 1 + 3 / + 
;
: x' a cos r * ;
: y' a sin r * ;
: c x' 2 ** y' 2 ** + 1 - abs .4 ** 1.2 swap - abs 3 ** ;

c
