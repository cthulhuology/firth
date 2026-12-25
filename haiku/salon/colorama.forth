: square dup * ;
: len square swap square + sqrt ;
: dist swap -rot - -rot - len ;
: pos 1.0 + 2.0 / ;
: ball t * cos pos swap t * sin pos x y dist 2 sqrt / ;

2 3 ball
3 2 ball
7 5 ball
