: x x 0.5 - ;
: y y 0.5 - ;
: r x x * y y * + sqrt ;
: a y x atan2 ;

a t 0.7 * 0.1 + sin pi * + abs log
a t 1.2 * 0.3 + sin pi * + log abs y x ** log abs * 
a t 0.5 + sin pi * + log abs x y ** log abs *
