\ A S D Keys
0 @ 5 button dt * + 0 !
0 @ 1 button dt * - 0 !
1 @ 3 button dt * + dt .5 * - 0 max 1 !

: x x 0 @ + ;
: y y 1 @ + ;
1 y 2 * -
x y 2 * 8 ** t 9 / sin * + .5 -
abs
2dup
>
.5 y - *
-rot

45 *
>
3 1 y 1.8 * - /
t 1 mod 6 *
+ floor 2 mod 1 y 1.8 * - * 4 /
*
+

dup 0 = .5 y - * .75 **

y .5 < *
over + over

1
x
t 9 / cos
+
12 * sin 30 / y .6 - < *
+

1.5 y 1.3 * - y .5 > * -
