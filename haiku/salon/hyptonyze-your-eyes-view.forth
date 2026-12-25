: d dup ;
: ' .40 - ;
: r x ' d * y ' d * + sqrt ;
: lx t 7 + 1.45 * sin 2 / ;
: ly t 7 + 1.7 * sin 2 / ;
: lr lx d * ly d * + .506 + sqrt ;
: z r 420 * sin .7 * ;
: m lr / * 0 max ;
x ' r / z * lx m
y ' r / z * ly m
r 80 * cos .40 * .59 +
.4 r 20 * cos 1 + 6 / + m
+ +
1
x ' lx - d *
y ' ly - d *
+ sqrt
- 0 max *
push x y sample
r@ * rot
r@ * rot
pop * rot
