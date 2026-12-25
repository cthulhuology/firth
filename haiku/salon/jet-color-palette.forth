( jet color palette )
( (c) <darkstar> 2018 )
: r ( x -> r ) 3 * 1 - ;
: g ( x -> g ) 0.5 - abs 6 * 2 swap - ;
: b ( x -> b ) 1 swap - 2 * 1 - ;
: x x y t cos * + t 5 / + 1 mod ;
: jet x r x g x b ;
jet
