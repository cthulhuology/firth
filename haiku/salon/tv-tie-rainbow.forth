: s swap ;
: r
y > s
x > * s
y < * s
x < *
;
: c
x s - 2 **
y .1 - 2 ** + sqrt
;
: cb c .02 < + ;
: ca c .01 < 2 / - ;
: b
1 y - + 20 ** s
1 x - + 20 ** + s
y + 20 ** + s
x + 20 ** +
1 min ;

x y  1
x 1.3 * .63 - abs over ** over y 2 * 1.2 - abs s ** + .5 rot / **
dup -rot
/
over 9 * abs 4 ** **
s .1 max .1 - * 5 * 1 min

+ 

 3 /
1 .1 .1 .1 .3 b -
*
0 0 0 .2 b -.02

dup 2dup b -
.1 .08 .20 .12 r  .11 .09 .19 .11 r 2 / -
.35 cb .35 ca
.45 cb .45 ca
.55 cb .55 ca
.65 cb .65 ca
-
+
dup dup

x 3 * sin * rot x 3 * cos * rot x 3 * cos negate *
