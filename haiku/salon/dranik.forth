 : sqr dup * ;
: r 0.3 ;
: dr t sin r * ;
: dx x 0.5 - ;
: dy y 0.5 - ;
dx sqr dy sqr + sqrt r <
dx dr <
and
