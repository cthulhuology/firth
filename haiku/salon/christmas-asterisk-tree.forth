: x x .5 - t 6 mod 1 + * 0.5 + ;
: y y .8 - t 6 mod 1 + * 0.8 + ;
: square ( n -- n ) dup * ;
: ang ( x y -- n ) 0.5 - swap 0.5 - atan2 ;
: dist ( x y -- n ) 0.5 - square push 0.5 - square pop + ;
: asterisk ( x y -- f ) 2dup ang pi / 2.5 * 1 mod 0.5 < push dist .1 < pop and ;

( Thanks DarkstarAG )
: alpha ( -- n ) pi 10 / ;
: beta y x ang pi + pi 5 / 2 * mod pi 5 / - abs ;
: b ( n -- ) alpha sin * 
             alpha cos beta sin *
             beta cos alpha sin * + / ;
: star ( n -- ) b square y x dist > ;
: starglow ( n -- ) 1 swap b square y x dist - .1 pow - ;
: light ( x y -- ) dist 1 swap - ;

x 25 * 1 mod y 25 * 1 mod asterisk 0.35 star and
x 7 * 4 mod 2 - y 7 * 4 mod 2 - asterisk
x 7 * 4 mod 2 - y 7 * 4 mod 2 - light 0.7 * +
x 0.5 - abs 0.4 / y 0.3 - negate < * +

0.35 starglow
x 5 * 1 mod y 5 * 1 mod asterisk x 0.5 - abs 0.4 / y 0.3 - negate < * +
x 25 * 1 mod y 25 * 1 mod asterisk 0.45 star and 0.4 starglow * +
0.5 starglow
