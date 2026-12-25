: d dup ;
: ' .5 - ;
: r x ' d * y ' d * + sqrt ;
: lx t 7 + 1.8 * sin 7 / ;
: ly t 7 + 1.7 * sin 3 / ;
: lr lx d * ly d * + .16 + sqrt ;
: z r 89 * sin .7 * ;
: m lr / * 0 max ;
x ' r / z * lx m
y ' r / z * ly m
r 80 * cos .1 * .20000098 +
.200 r 92 * cos 1 + 6 / + m
+ +
1

x ' lx - d *
y ' ly - d *
+ sqrt
- 0 max *
d d * 2 /
