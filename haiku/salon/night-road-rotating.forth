( How to add rotation to any haiku: )
: t' t 2 * cos 2 / ;
: x' t' cos x .5 - * t' sin y .5 - * - ;
: y' t' sin x .5 - * t' cos y .5 - * + ;
: x x' .5 + ; : y y' .5 + ;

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
