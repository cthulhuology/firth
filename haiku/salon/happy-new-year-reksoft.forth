: q pop ;
: new push ;
: d dup ;
: ^2 d * ;
: zm ^2 swap ^2 + sqrt ;
: u rot q q over * 1 rot d new - rot * + ;
: year u u u q drop ;
: happy new new new ;
: 8p happy happy new new ;
: w 1 1 1 ;
: b x y 0 q - q t + 1 mod 1 - z+ zm .01 < ;
: 4b b b b b or or or ;
: c
.5 1.5 .3 1 .6 1.2 .1 1.5
.9 .5 .4 1.2 .8 1.74 .17 1.1
8p 8p 4b 4b or ;
: s .2 .1 x * - 0 .2 .05 x * - ;
: ee .1 1 x 2 / - .1 ;
: t x y max x y min 2dup new new 2 * < q d q - .2 * q d .1 - new + - abs .02 q d new .1 + * < and or ;
: m x y - abs 0.03 x * 0.005 + < ;
: e m .8 new t t t t t t t t q drop ;
: r 1 1.6 * x - 1.6 x 1.9 * - .1 ;
: rb x y -.6 -.45 z+ zm 0.15 < ;
: a 1 x .5 - 1.3 * - 0 0 ;
: b y .4 > y  x 1.2 * .2 - < y 1.25 x 1.2 * - < and and ;
: bl 0 0 0 ;
: bll y .4 > y  x .15 * .325 + < y .685 x .4 * - < and and ;
s 
w happy c new year
ee happy e new year
r happy rb new year
a happy b new year
bl happy bll new year
