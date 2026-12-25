: tween ( x a b - y ) over - rot * + ;
: tri ( x - y ) 0.5 - abs negate 1 + ;
: repeat ( x n - y ) * 1 mod ; 
: stairs ( x n - y ) dup push * floor pop / ;
t 3 * cos x 12 stairs 10 repeat tri 
y 12 stairs 10 repeat tri tween
