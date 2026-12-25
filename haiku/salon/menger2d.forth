( Base fractal of Menger Sponge )
: ifelse ( a b k - k==1?a:b ) 1 over - negate z* * ;
: n 1 + 2 / ;
: k 1.05 ;
: f1 ( q -> f ) .5 < ;
: f2 ( q -> f ) t cos - abs ;
: f  ( a b -> f ) k * * cos abs dup f1 swap f2 t cos n .5 < ifelse ;
: tri ( k -> c ) 3 swap pow dup >r y f r> x f * ;
1 1 tri - 3 tri - 5 tri -
1 2 tri -
1 4 tri -
