: x x 0.5 - ;
: y y 0.5 - ;
x 5 * 2 pow 1 mod
1 y - 5 * 2 pow 1 mod *
x 5.2 * 2 pow 1 mod
1 y - 5.1 * 2 pow 1 mod *
2dup + 2 / swap
rot y x .4 * + + -rot
