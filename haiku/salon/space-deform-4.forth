: cs 63.5 * .3 - cos ;

( deform x and y )
: x' x .5 - dup * y .5 - dup * + sqrt ;
: y' x' sin x .5 - 1 y .5 - - / + ;

: tween ( a b t - ) 100 mod sin dup rot * -rot 1 - negate * + ;

: astroida ( x y R - f ) 0.6667 ** swap .6667 ** - swap .6667 ** - negate ;

( coordinate mesh )
x x' t tween dup >r cs 2 /
y y' t tween dup >r cs 2 /

( draw in deformed space )
r> r> -.7 -.7 z+ .3 astroida .1 - abs .03 <
