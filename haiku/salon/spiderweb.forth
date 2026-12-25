: x x 0.5 - ;
: y y 0.5 - ;
: ang  x y atan2 ;
: dist   x x * y y * + sqrt ;
ang 20 * cos 10 pow
dist 70 * cos 10 pow max
dist 0.47 < *
dup dup
