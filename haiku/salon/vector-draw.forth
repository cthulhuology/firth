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

9 1 t sin + 4 2 t sin + 6 rect
4 12 2 3 5 circle
5 2 3 3 fillcircle -
8 2 3 7 fillcircle +
3 t sin 180 * dup 30 + 4 4 ray

