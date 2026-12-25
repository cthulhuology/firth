: x x .5 - ;
: y y .5 - ;

: u x y / sqrt log ;
: v x y * sqrt ;

: m t sin ;
: b t cos 1 + 4 / ;

: d - abs ;

u v m * - .4 mod b d .1 <
0
v u m * - .4 mod b d .1 <
