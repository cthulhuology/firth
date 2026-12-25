: dot x - 10 * dup * swap y - 10 * dup * +   1 swap - 0 max - ;
: edge 1 x .5 - 2 * dup * y .5 - 2 * dup * + 20 pow - * ;
: dots .35 .35 dot .35 .65 dot .65 .35 dot .65 .65 dot edge ;
: x2 x t cos * y t sin * + ;
: y2 y t cos * x t sin * - ;
1 x2 .3 - dup dup * * y2 .2 - dup * + - dots
1 x2 .2 - dup dup * * y2 .1 - dup * + - dots .95 *
2dup + 5 /
x2 2 pow y * 2 / +
1 x2 .5 - 2 * dup * y2 .5 - 2 * dup * + 8 pow -
