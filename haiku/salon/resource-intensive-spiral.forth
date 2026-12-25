: x x .5 - ;
: y y .5 - ;
: sqr dup * ;
: r x sqr y sqr + sqrt 12.5663706143592 * ( 2pi / .5 ) ;
: th y x atan2 2 pi * mod ;
: ++ dup @ 1 + swap ! ;
: arc th + r - abs .01 < ;
: arcmask t 2 * 12 mod r > ;
: offset .3 0 @ * ;
: offset++ offset 0 ++ ;
: f0 offset++ arc or ;
: f1 f0 f0 ;
: f2 f1 f1 ;
: g f2 f2  ;

0 0 !

0 g arcmask and

1 3 / 0 !
0 g arcmask and

2 3 / 0 !
0 g arcmask and
