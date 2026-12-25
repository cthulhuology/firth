( Bonne projection )
: ^2 dup * ;
: r ( x y - r ) ^2 swap ^2 + sqrt ;
: n 1 + 2 / ;
: asin dup ^2 1 - negate sqrt / ;
: ctg tan 1 swap / ;
: x x .5 - 2 * pi * ;
: y y .5 - 1 * pi * ;
: fi y ;
: lam x ;
: fi1 t 2 / pi 4 / * cos pi * ;
: ro fi1 ctg fi1 + fi - ;
: e lam fi cos * ro / ;
: xx ro e sin * ;
: yy fi1 ctg ro e cos * - ;
xx 12 * cos 15 pow 2 *
yy 12 * cos 15 pow 2 *
