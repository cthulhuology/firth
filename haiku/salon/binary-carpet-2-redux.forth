: d ( x n - d ) 2 swap ** / floor 2 mod ;
: rotate dup sin swap cos z* ;

x y t 5 / rotate 6 * 1 mod 8 * floor negate d
