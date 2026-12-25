: x x 2 * 1 - ;
: y y 2 * 1 - ;
: d dup ; : o over ;
: l
o -2 * o / 4 t 3 / sin + + >r
o x * o / >r
o y * o / 1 + d 1 -
10 **

r> r> ( rotate )
2dup t 3 / cos * swap t 3 / sin * - >r
t 3 / sin * swap t 3 / cos * +

10 ** +
r> 10 ** + sqrt 1 -
min
rot + swap ;
0
x d * y d * + 4 + sqrt
l l l l l l
drop
5 / 2 ** 1 over - 2dup + 2 / -rot 1 swap -
( www.thesands.ru/forth-demotool )
