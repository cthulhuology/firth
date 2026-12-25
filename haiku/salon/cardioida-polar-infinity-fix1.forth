( test of visualizing equation polar r=F[phi,a], r=2a[1+cosphi] )
: ^2 dup * ;
: ^3 dup dup * * ;
: x' x .5 - ;
: y' y .5 - ;
: r' x' y' atan2 2 * t pi * - cos .2 - ^3 2 / ;
: r x' ^2 y' ^2 + sqrt ;
: cardioida r' r - abs .02 < ;

cardioida
