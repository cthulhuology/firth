( Boo - oops! 18+ :O )
( : to-moderator too-explicit if remove-it then ; )
: cir ( r x y ) y - dup * swap x - dup * + sqrt - 25 * exp 3 / + ;
: p1 t 4 * sin 1 - 12 / + ;
: p2 t 4 * -.75 + sin 1.2 - 17 / + ;

: *censored* x .05 < x .95 > or y .05 < or y .95 > or ( .05 + ) * ; 

: rr 0
.35 .2 .0 p1 cir
.05 .2 .28 p2 cir
.35 .8 .0 p1 cir
.05 .8 .28 p2 cir 1 min
;
: gg 0
.35 .2 .0 p1 cir
.05 .2 .28 p2 cir
.35 .8 .0 p1 cir
.05 .8 .28 p2 cir .05 min
;
: bb 0
.35 .2 .0 p1 cir
.05 .2 .28 p2 cir
.35 .8 .0 p1 cir
.05 .8 .28 p2 cir .2 min
;

rr *censored*
gg *censored*
bb *censored*
