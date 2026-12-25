: x1 .3 ;
: x15 .35 ;
: x2 .4 ;
: x3 .6 ;
: x35 .65 ;
: x4 .7 ;
: y1 .1 ;
: y15 .15 ;
: y2 .2 ;
: y3 .45 ;
: y35 .5 ;
: y4 .55 ;
: y5 .8 ;
: y55 .85 ;
: y6 .9 ;
: wl x x15 > x x35 < and and ;
: hl1 y y35 > y y55 < and and ;
: hl2 y y15 > y y35 < and and ;
: a y y5 > y y6 < and wl or ;
: g y y3 > y y4 < and wl or ;
: d y y1 > y y2 < and wl or ;
: f x x1 > x x2 < and hl1 or ;
: b x x3 > x x4 < and hl1 or ;
: e x x1 > x x2 < and hl2 or ;
: c x x3 > x x4 < and hl2 or ;
: dv t 10 mod ;
: tc dv swap < swap dv swap >= and ;
0
0 1 tc 0 a b c d e f and or
1 2 tc 0 b c and or
2 3 tc 0 a b d e g and or
3 4 tc 0 a b c d g and or
4 5 tc 0 b c f g and or
5 6 tc 0 a c d f g and or
6 7 tc 0 a c d e f g and or
7 8 tc 0 a b c and or
8 9 tc 0 a b c d e f g and or
9 10 tc 0 a b c d f g and or
dup dup
