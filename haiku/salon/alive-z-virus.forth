: x x .5 - 6 * t .9 * sin + ;
: y y .5 - 6 * t .2 * sin + ;
: r x x * y y * + sqrt ;
: a y x atan2 pi 8 / t sin * + ;
: x a cos r * ; : y a sin r * ;
x y ( R G ) : i 2dup z* ; 
i i i log ( R G )
.8 t 5 * sin .5 * + r - ( R G B )
1.7 r - ( R G B T )
