( Yet another trying ...
8600 GTX OK )

: z^2 2dup z* ;
: z^3 2dup 2dup z* z* ;

: xy x y -.5 -.5 z+ ;
: r xy 2dup negate z* + sqrt ;

xy swap t sin t cos z* z^3 z^2 + 1e6 * 
r .45 < *
r .11 > *
r .3 < +
r .49 < r .48 > *
