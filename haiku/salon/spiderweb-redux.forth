: x x 0.5 - ;
: y y 0.5 - ;
: ang  x y atan2 ;
: dist   x x * y y * + sqrt ;
ang t 20 mod * cos 10 pow
dist 70 * cos 10 pow max
dist 0.47 < *
dup dup
