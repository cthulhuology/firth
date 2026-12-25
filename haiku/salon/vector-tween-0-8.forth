( Draw a Ring: tween 0 <-> 8 )
: ellipse ( x y r1 r2 e )
-rot >r >r dup >r >r y - r> / dup * swap x - r> * dup * + sqrt dup r> > swap r> < and
;

: ring ( x y r1 r2 ) >r >r y - dup * swap x - dup * + sqrt dup r> > swap r> < and ;

: tt t sin 1 + 2 / ;
tt .5 .5 .32 .38 1.25 ellipse *

1 tt -
.5 .73 .2 .25 ring
.5 .27 .2 .25 ring or *
