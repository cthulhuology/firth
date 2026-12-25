: n 1 + 2 / ;
: xn x .5 - ;
: yn y .5 - ;
: r@ r> dup >r ;
: x' ( t - x1 ) dup cos xn * swap sin yn * - ;
: y' ( t - y1 ) dup sin xn * swap cos yn * + ;
: line-test ( t p1 p2 - ) >r >r >r r@ y' abs 0.01 - 1 - negate 200 ** r> x' r> ( p1 ) - abs r> ( p1 ) < * ;

: arc pi * 2 * 4.86 + ;
: subs t arc .17 .26 line-test 10 / ;
: ss t floor 60 / arc .70 .23 line-test 10 / ;
: mm t 3510 / arc .12 .17 line-test y / ;
: hh t 4978 / 17 * arc .05 .11 line-test ;

: xy t 1 mod 0.5 - y 0.7 - ;
: rr xy 2 ** swap 2 ** + sqrt ;
: ticks xy rr dup .39 > swap .43 < * >r atan2 3.1415926535 * 1.4 + sin abs 200 ** 1.0 / r> * + ;
: ticks2 xy rr dup .422 > swap .43 < * >r atan2 30 * 1.3 * sin abs 210 ** 1.0 / r> + + ;
: circle rr dup .47 - abs 64 * -2 ** * + ;
: pimpka rr 1.02 - abs 290 ** 100 * max ;
: decor ticks ticks2 circle pimpka ;

ss subs .5 - max decor
mm subs .25 * max decor
hh subs y * max decor

1 swap * rot
1 swap + rot
1 rot - rot
1 x .5 - 2 * dup * y .5 - 2 * dup * + 8 pow -
