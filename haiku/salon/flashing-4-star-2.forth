( [2016-06-29] Publish button not work )
( Flashing 4-star )
: x x .5 - ;
: y y .5 - ;

: rotate ( x y a - x' y' )
dup cos >r sin negate r> z* ;

x y * abs t 10 * sin 1 + 2 / - abs 11 pow

x y .2 t * rotate * abs t 10 * sin 1 + 2 / - abs 11 pow

x y -.2 t * rotate * abs t 10 * sin 1 + 2 / - abs 11 pow
