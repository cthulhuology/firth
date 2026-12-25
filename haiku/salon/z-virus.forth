: x x .5 - 4 * t .9 * sin + ;
: y y .5 - 4 * t .2 * sin + ;
: r x x * y y * + sqrt ;
x y ( R G ) : i 2dup z* ; 
i i i log ( R G ) .8 r - ( R G B )
1.7 r - ( R G B T )
