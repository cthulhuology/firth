
: square dup * ;
: dist square swap square + sqrt tan tan tan tan tan tan tan cos ;
: center 0.5 - swap 0.5 - ;

x y center 2dup dist push atan2 pop 
swap 10 * t + cos 1 +  4 /
- abs 1 + 1 swap / square square
