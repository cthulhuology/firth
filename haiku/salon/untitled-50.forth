: cent x .5 - 2 * y .5 - 2 * ;
: square dup * ;
: ang cent atan2 pi + pi / 2 / ;
: dist cent square swap square + sqrt ;
ang 5 * 1 mod dist .3 - <
