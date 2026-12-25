: c 0.5 - ;
: s dup * ;
: d x c s y c s + ;
: cir d > swap d < and ;
: draw dup 0.09 + cir ;
t 10 mod 20 /
draw

x 90 * tan
y 90 * tan
t 5 * sin
* *
dup t 1 * tan *
dup t 1 * tan *
