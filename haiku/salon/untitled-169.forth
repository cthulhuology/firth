: dot x - 10 * dup * swap y - 10 * dup * +   1 swap - 0 max - ;
: edge 1 x .5 - 2 * dup * y .5 - 2 * dup * + 20 pow - * ;
: dots .35 .35 dot .35 .65 dot .65 .35 dot .65 .65 dot edge ;
1 x .3 - dup dup * * y .2 - dup * + - dots
1 x .2 - dup dup * * y .1 - dup * + - dots .95 *
2dup + 5 /
x 2 pow y * 2 / +
1 x .5 - 2 * dup * y .77 - 2 * dup * + 8 pow -
