( WTF? previous not work )
( fixed for GTX 460 )
: xy x y -.5 -.5 z+ ;
: r xy 2dup negate z* + sqrt ;

xy swap t sin t cos z* 2dup 2dup z* z* 2dup z* + 1e10 *
5 **
r .45 < *
r .1 > *
r .3 < +
r .49 < r .48 > *
