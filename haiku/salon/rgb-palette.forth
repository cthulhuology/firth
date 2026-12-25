( Make colored corners of XY-square )
: ^2 dup * ;
: ^3 dup ^2 * ;
: q ^2 swap ^2 + 7 pow ;
: r x y q ;
: g 1 x - y q ;
: b x 1 y - q ;
: a 1 x - 1 y - q ;
r g b a + y atan2 y 0.15 - x atan2
