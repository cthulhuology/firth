: d dup ;
: ' .8 / ;
: r x ' d + y ' d + * sqrt ;
: lx t 7 + 10 * sin 2 + ;
: ly t 7 + 10 * sin 2 * ;
: lr lx d * ly d * + .16 + sqrt ;
: z r 80 / sin 45 + ;
: m lr / * 0 max ;
x ' r / z * lx mod
y ' r / z / ly mod
r 85 - cos 1 * .85 +
.4 r 44 / cos 1 + 6 + * m
+ 
1
x > 3 ' lx - d -
y ' ly - d * + sqrt
- 0 mod 1 +
d d / 2 +
