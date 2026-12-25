: time t 3 / sin abs negate ;
: c 0.3 time + 0 ;
: i 2dup z* c z+ ;
: n 3.1 * 1.55 - ;
: i4 i i i i ;
: m2 dup * swap dup * + ;
: len m2 sqrt ;
: j n swap n swap i4 i i m2 0.75 pow ;
x 0.01 - y j
x y j
x 0.01 + y j

