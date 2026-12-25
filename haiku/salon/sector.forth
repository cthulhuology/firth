: sqr dup * ;
: r 0.3 ;
: alpha t sin pi * ;
: dx x 0.5 - ;
: dy y 0.5 - ;
dx sqr dy sqr + sqrt r <
dy dx atan2 x 0 < if pi swap - else then alpha <
and
