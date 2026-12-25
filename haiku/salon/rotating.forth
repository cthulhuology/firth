
: d dup ;
: ' .5 - ;
: r x ' d * y ' d * + sqrt 50000 / ;
: lx t 7 + 1.9 * sin 2 / ;
: ly t 7 + 1.7 * sin 2 / ;
: lr lx d * ly d * + .16 + sqrt ;
: z r 80 * cos .7 * ;
: m lr / * 0 max ;
x ' r / z * lx m
y ' r / z * ly m
r 8 * sin .15 * .85 +
.4 r 40 * sin 1 + 6 / + m
+ +
1
x ' lx - d *
y ' ly - d *
+ sqrt
- 0 max *
d d * 2 /
