: x x .5 - ; : y y .5 - ;
: ^2 dup * ;
: r x y 2dup negate z* + sqrt ;
y x ^2 t sin t cos z* 2dup 2dup z* sqrt z* 2dup z* + 0.1 pow

r 0.45 > 1e-4 < *
r 0.1 < +
r .49 < r .48 > * 
 
