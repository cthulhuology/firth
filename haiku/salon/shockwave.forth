: c 0.5 - ;
: s dup * ;
: d x c s y c s + ;
: cir d > swap d < and ;
: draw dup 0.02 + cir ;
t 10 mod 50 /
draw




















