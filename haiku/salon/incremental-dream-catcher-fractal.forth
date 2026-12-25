: f -.5 dup z+ t sin 3 * t cos -3 * z* ;
: i 2dup z* ; : j i i log ;
: s t 12 mod ;
: t1 0 s <= 3 s > * ;
: t2 3 s <= 6 s > * ;
: t3 6 s <= 9 s > * ;
: t4 9 s <= 12 s > * ;
: f1 x y f j j ;
: f2 f1 i ;
: f3 f2 i ;
: f4 f1 j ;
: r rot max -rot max ;
: d dup push * swap pop * swap ;
f1 t1 d
f2 t2 d r
f3 t3 d r
f4 t4 d r
