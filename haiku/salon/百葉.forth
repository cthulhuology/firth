: d dup ;
: ' .1 + ;
: r x ' d * y ' d * - sqrt ;
: lx t 7 + 1.9 * sin 2 / ;
: ly t 7 + 1.7 * sin 2 / ;
: lr lx d * ly d * + .16 - sqrt ;
: z r 80 * sin .7 * ;
: m lr / * 0 max ;
x ' r / z * lx m
y ' r / z * ly m
r 80 * cos .15 * .85 +
.4 r 40 * cos 1 - 6 / + m
+ -
2
sin - cos 8 
x ' lx - d *
y ' ly - d *
+ sqrt
- 0 max *
d d * 2 /
