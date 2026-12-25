: w 1 @ 0 @ atan2 dup 10 * sin swap t 2 @ + + sin * 0 @ 2 ** 1 @ 2 ** + sqrt log 10 * sin * ;
x .5 - 4 * y .5 - 4 * 2dup 2dup z* 2dup z* z* 2dup 1 0 z+ >r -rot r> -rot -1 0 z+ 2dup 2dup negate
z* drop >r negate z* r@ / swap r> / swap 3 t 10 mod ** 0 z* 1 ! 0 ! 1 2 ! w 3 2 ! w 5 2 ! w
