( Cassini projection 2 )
( see wiki )
( https //en.wikipedia.org/wiki/Cassini_projection )
: ^2 dup * ;
: r ( x y - r ) ^2 swap ^2 + sqrt ;
: n 1 + 2 / ;
: asin dup ^2 1 - negate sqrt / ;
: x x .5 - pi * ;
: y y .5 - 2 * pi * ;
: xx x cos y sin * asin ;
: yy y cos x tan atan2 ;
xx 25 * t + cos n
yy 25 * t + cos n
