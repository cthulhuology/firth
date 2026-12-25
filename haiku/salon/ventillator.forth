: xy x y -.5 -.5 z+ ;
: r xy 2dup negate z* + sqrt ;
xy swap t sin t cos z* 2dup 2dup z* z* 2dup z* + .01 **
r .45 > * 1e-4 <
r 0.1 < +
r .49 < r .48 > *
 
