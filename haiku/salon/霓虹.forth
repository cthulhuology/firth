: sine push x * t pop * + sin y 0.5 - 4 * - 0.3 ** 1 swap - ;

: y y .5 - 6 * t .2 * cos + ;

7.5 5 * pi * pi sine
t 7 * cos .5 * + r - ( R G B )
5.9 5 * pi sine
t 3 * cos .5 * + r - ( R G B )
8.5 5 * pi sine
t 5 * cos .5 * + r - ( R G B )
