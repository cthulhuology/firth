: xs pop dup push + ;
: x1 0.14 xs ;
: x2 0.22 xs ;
: x3 0.38 xs ;
: x4 0.46 xs ;
: y1 0.22 ;
: y2 0.3 ;
: y3 0.46 ;
: y4 0.54 ;
: y5 0.7 ;
: y6 0.78 ;
: m1 x x1 > x x4 < * ;
: m2 y y1 > y y6 < * ;
: m m1 m2 * ;
: a y y5 > ;
: g y y3 > y y4 < * ;
: d y y2 < ;
: f x x2 < y y3 > * ;
: e x x2 < y y4 < * ;
: b x x3 > y y3 > * ;
: c x x3 > y y4 < * ;
: ef x x2 < ;
: bc x x3 > ;
: p1 over dup ;
: p2 >= swap ;
: p3 < * ;
: digit
p1 0 p2 1 p3 a bc d ef + + + * +
p1 1 p2 2 p3 bc * +
p1 2 p2 3 p3 a b d e g + + + + * +
p1 3 p2 4 p3 a bc d g + + + * +
p1 4 p2 5 p3 bc f g + + * +
p1 5 p2 6 p3 a c d f g + + + + * +
p1 6 p2 7 p3 a c d ef g + + + + * +
p1 7 p2 8 p3 a bc + * +
p1 8 p2 9 p3 a bc d ef g + + + + * +
p1 9 p2 10 p3 a bc d f g + + + + * +
swap drop m * pop drop ;
0.4 push
t 10 mod 0
digit
0 push
t 10 / 6 mod 0
digit +
dup dup
