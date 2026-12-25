: x x .5 - ; : y y .5 - ;
: r x x * y y * + sqrt ;
: ring r < swap r > * ;
.2 .1 ring .4 .3 ring
