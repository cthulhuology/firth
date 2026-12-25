( Why 'r@' not defined ? )
: sinn sin 1 + 2 / ;
: y y 2 * ;
: wave ( pos - k )
>r x 3 * t 2 * + sinn r> - 2 / y - abs 0.01 - abs sin 14 pow
;
: r@ pop dup push ;

2 wave 2 * >r

( R ) 0.6 wave r@ +
( G ) r@ 
( B ) -3 wave r@ +

r> drop
