: ^2 dup * ;
: d ( x n - d ) 2 swap ** / floor 2 mod ;

y x atan2 x ^2 y ^2 + t + cos 10 * floor negate d
