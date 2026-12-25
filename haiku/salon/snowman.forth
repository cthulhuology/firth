: square dup * ;
: circle ( r x y ) y - square swap x - square + sqrt swap < ;

0.2 0.5 0.2 circle
0.15 0.5 0.45 circle +
0.13 0.5 0.65 circle +
0.02 0.45 0.68 circle -
0.02 0.55 0.68 circle -
0.01 0.45 0.62 circle -
0.01 0.47 0.61 circle -
0.01 0.49 0.61 circle -
0.01 0.51 0.61 circle -
0.01 0.53 0.61 circle -
0.01 0.55 0.62 circle -
dup dup
