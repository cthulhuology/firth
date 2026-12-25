: x' x 1 - abs ;
: k t sin 1 + ;
: kb 3 k / ;
: n 0.3 - pi k * * ;
: f y n sin abs x' n 0.2 * mod kb * 
y n sin abs x n 0.2 * mod kb * + ; 
: rainbow ( .f - r g b )
dup 3 * 1 + sin swap
dup 3 * 0 + sin swap
dup 3 * 5 + sin swap drop ;

f t sin * rainbow
