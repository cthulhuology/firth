: x0 0 ;
: y0 1 ;
: grid x0 @ .5 + 0.1 mod 0.0025 < y0 @ .5 + 0.1 mod 0.0025 < or ;
: offset x0 @ y0 @ z+ y0 ! x0 ! ;
: rotate negate x0 @ y0 @ rot dup cos swap sin z* y0 ! x0 ! ;
: zoom x0 @ y0 @ rot 0 z* y0 ! x0 ! ;
x .5 - x0 !
y .5 - y0 !
t sin abs 3 * zoom
t 10 / rotate 
.41 -.05 offset
grid

: pc x0 @ 32 * floor 
dup 1 + 9 / floor - ;
: pr y0 @ 32 * floor ;
: printrow 2 pc pow / floor 2 mod ;
: data
0 swap
dup 0 = 31599 * 0 z+
dup 1 = 18724 * 0 z+ 
dup 2 = 31183 * 0 z+ 
dup 3 = 31207 * 0 z+
dup 4 = 23524 * 0 z+
dup 6 = 29679 * 0 z+
dup 7 = 31012 * 0 z+
dup 8 = 31727 * 0 z+
dup 9 = 31719 * 0 z+
5 = 29671 * +
8 rot pow / floor 8 mod
;
pr t 10 mod floor data 
16 * pr t 10 / 6 mod floor data + 
16 * pr t 60 / 10 mod floor data +
16 * pr t 600 / 6 mod floor data +
16 * pr t 3600 / 10 mod floor data + 
16 * pr t 36000 / 10 mod floor data + 
printrow
dup
