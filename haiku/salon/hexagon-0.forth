( : >z0 -.5 -.5 z+ ;
: rotate [ x y a - x' y' ] dup sin >r cos r> z* ;
: x x y >z0 2 2 z* t rotate drop ;
: y x y >z0 2 2 z* t rotate swap drop ;
)

: x x .5 + 2 / 0.24 - ;
: y y .5 + 2 / 0.06 - ;
: hexagon ( - k )
x y 3 sqrt / - abs 0.1 <
x 0.5 - y 3 sqrt / + abs 0.1 < and
y 0.435 - abs 0.091 < and ;

hexagon
