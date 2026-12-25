: ' .5 - 5 * ;
: sq dup * ;
: ^ ' t 1 * sin sq -.2 * exp * ;
: x2 x ^ sq ;
: y2 y ^ sq ;
: t1 x2 y2 + 3 pow ;
: t2 x2 y2 - sq ;
: quadrifolium t1 t2 - ;
: ish quadrifolium 0.0000001 < ;
: noh quadrifolium 0.0000001 >= ;
noh -3 quadrifolium * * ish 
.19 -
