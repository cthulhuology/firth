: square dup * ;
: ang 0.5 - swap 0.5 - atan2 ;
: dist 0.5 - square push 0.5 - square pop + ;
: star 2dup ang pi / 2.5 * 1 mod 0.5 < push dist .1 < pop and ;
x y star
