: x x .5 - ; : y y .5 - ;
: r x dup * y dup * + sqrt ;
: a y x atan2 pi pi + / 1 mod ;
: a+ a + 1 mod ;
: z .5 - abs 2 * ;
a z  -.333 a+ z  .333 a+ z
a t - 1 mod .1 <
