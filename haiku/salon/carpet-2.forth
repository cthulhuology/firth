: co 0.1 mod 0.05 - dup * ;
: o * 1 mod ;
: f >r x co y co + dup sin swap r> + / ;
.002 f 50 o
.001 f 11 o
.003 f 20 o
