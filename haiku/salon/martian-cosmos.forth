: s 2 ** ;
: star
x rot - abs sqrt
y rot - abs sqrt
+ s swap <
;
: m PI * sin 1 + 2 / s * * ;
: cir x .95 - s y .4 - s + .16 <
2 x y m 1.5 y x m
2dup >r >r
+ .25 <
r> .35 - .4 * s r> .26 - 1.2 * s + .25 < + ;
: k .06 .3 .2 star + .04 .25 .7 star ;

.03 .1 .5 star k +
cir not * k +
cir * y .2 - + k -
-rot
