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

x 25 * 1 mod y 25 * 1 mod asterisk 0.35 star and
0.35 starglow
x 25 * 1 mod y 25 * 1 mod asterisk 0.45 star and 0.4 starglow * +
0.5 starglow
