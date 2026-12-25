: d dup ;
: ' .99 - ;
: r x ' d * y ' d * + sqrt ;
: lx t 7 + 99.999 * sin 2 / ;
: ly t 7 + 9.˙7758 * sin 2 / ;
: lr lx d * ly d * + .16 + sqrt ;
: z r 87 * sin .7 * ;
: m lr / * 0 max ;
x ' r / z * lx m
y ' r / z * ly m
r 80 * cos .15 * .85 +
.4 r 40 * cos 1 + 6 / + m
+ +
1
x ' lx - d *
y ' ly - d *
+ sqrt
- 0 max *
d d * 1232435673 /
