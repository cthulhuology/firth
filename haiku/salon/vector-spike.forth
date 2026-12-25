( ONLY HARD CODE ! )
( OWG! Draft Pic ... )

: rotate dup sin swap cos z* ;
: line0 ( len wid - f ) y > swap x > and ;

: line1 ( len wid x0 y0 - f )
y - abs rot < -rot x - abs > and ;

: line2 ( len wid x0 y0 a - f ) -rot y swap - x rot - swap rot rotate swap >r abs rot < swap r> abs > and ;
( [x1]<l&[y1]<w )

: wid 0.005 ;

(
.3 .01 line0
.3 .01 0.5 0.15 line1
.2 .05 t sin 1 + 2 / .5 t 2 * line2
)

: , pi * 180 / line2 or ;

x 3 * sin y 3 * sin *
0
0.11 wid .295 .807 -34 ,
0.104 wid .455 .815 45 ,
0.1 wid .53 .79 90 ,
0.095 wid .597 .635 -40 ,
0.1 wid .58 .54 -160 ,
0.08 wid .43 .45 -135 ,
0.08 wid .32 .45 135 ,
0.1 wid .17 .52 -10 ,
0.1 wid .14 .61 45 ,
0.1 wid .207 .77 90 ,

0.07 wid .25 .42 45 ,
0.09 wid .265 .31 -45 ,
0.08 wid .245 .25 0 ,
0.056 wid .205 .29 45 ,

0.07 wid .495 .42 -45 ,
0.09 wid .48 .31 45 ,
0.08 wid .5 .25 0 ,
0.056 wid .535 .29 -45 ,

0.05 wid .325 .535 -45 ,
0.06 wid .41 .53 35 ,

0.006 0.007 .32 .63 0 ,
0.006 0.007 .41 .63 0 ,

