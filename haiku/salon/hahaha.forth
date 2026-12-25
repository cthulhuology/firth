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
: circle ( penwidth c r x y - c*f ) yw - dup * swap xw - dup * + sqrt - abs rot width / < * g/ ;
: tria ( c x1 y1 x2 y2 x3 y3 - c*f ) TODO ;
: quad ( c x1 y1 x2 y3 x3 y3 x4 y4 - c*f ) TODO ;
: ray ( c deg1 deg2 x y - c*f ) xw rot - yw rot - swap atan2 rad swap over >= -rot <= * * ;
: line ( c w x1 y1 x2 y2 - ) 
TODO ;

8 3 4 4 fillcircle
16 .4 3 5 fillcircle
16 .4 5 5 fillcircle + +
16 .1 3 5 t 30 * sin 7 / + fillcircle -
16 .1 5 5 t 30 * sin 7 / + fillcircle -
16 2 4 4 t 30 * sin 4 / + fillcircle
16 2.4 4 5.3 t 30 * sin 4 / + fillcircle -
