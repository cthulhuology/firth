: square dup * ;
: ang x 0.5 - y 0.5 - atan2 ;
: dist x 0.5 - square y 0.5 - square + ;
ang pi / 2.5 * 0.25 - 1 mod 0.5 > dist .1 < and
