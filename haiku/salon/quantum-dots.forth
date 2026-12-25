: & - 8 * 2 ** 0 - ;
: r random 100 * ;
: e 1 -rot y & swap x & + - ;
: s mx my r ! r ! r @ r @ e ;
s s s
