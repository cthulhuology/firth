: xx x 0.5 - 2 * ;
: yy y 0.5 - 2 * ;
: square dup * ;
1 xx 0.2 - square yy 0.1 - square + -
xx square yy square + 0.6 < *
1 xx 0.3 - square yy 0.3 - square + -
xx square yy square + 0.6 < *
20 pow
dup
xx square yy square + 0.6 <
