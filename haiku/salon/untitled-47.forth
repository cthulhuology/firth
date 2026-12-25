: pi 3.1415926 ;
: pi2 pi 2 / ;
: tau pi 2 * ;
: h x 20 * t -1.5 * + sin ;
: v y 20 * t -1.3 * + cos ;

1 h t tau * sin + v pi * cos + -
1 h t pi * sin * v pi * sin + -
1 v t pi * cos * h pi2 * sin + -
