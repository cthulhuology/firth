( VectorDraw )
( c - color component, f - scale koef, c*f - force of color ) 
: width 8 ;
: greys 16 ;
: g/ greys / ;
: deg ( deg - rad ) 180 / pi * ;
: rad ( rad - deg ) 180 * pi / ;
: xw x width * ;
: yw y width * ;
: rect ( c x1 y1 x2 y2 - c*f ) yw > swap xw > * swap yw < * swap xw < * * g/ ;
: fillcircle ( c r x y - c*f ) yw - dup * swap xw - dup * + sqrt > * g/ ;

: cloud 0
16 .6 3.3 3.6 fillcircle max
16 1 4.3 4.2 fillcircle max
16 .6 5.4 4.3 fillcircle max
16 .7 6 3.7 fillcircle max
16 3.3 3 6 4 rect max ;

0 cloud max
0 cloud max
1 cloud /
