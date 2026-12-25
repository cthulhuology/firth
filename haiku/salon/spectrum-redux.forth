: x x t sin  y + * ;
: r? ( a b x - f ) rot over < -rot > and ;   
: ? push 0.1 -0.1 z+ pop 4 * r? ;
: r x 6 * 6 + sin ;
: g x 6 * 5 + sin ;
: b x 6 * 4 + sin ;
r 0 1 y ? 3 4 y ? or *
g 1 2 y ? 3 4 y ? or *
b 2 3 y ? 3 4 y ? or *
