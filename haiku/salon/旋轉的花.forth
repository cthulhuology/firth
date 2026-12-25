: square dup * ;
: dist square swap square + sqrt ;
: center 0.5 - swap 0.5 - ;

x y center 2dup dist push atan2 pop swap dup 
5 * t - sin 2 + 4.5 / 
swap 50 * t 10 * + sin 30 /
+
- 
abs 1 + 1 swap / 
square square
