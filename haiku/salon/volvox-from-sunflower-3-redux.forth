( How to add rotation to any haiku: )
: ^2 dup * ;
: r ( x y - r ) ^2 swap ^2 + sqrt ;
: fade x t 1.1 * cos - y t 1.3 * sin - r 1.1 + t 5 / sin 1 + 2 / 1.1 * pow ;
: x' t cos x .5 - * t sin y .5 - * - ;
: y' t sin x .5 - * t cos y .5 - * + ;
: x x' .5 + fade * ; : y y' .5 + fade * ;

: p 2 * 1 - ;
: r x p x p * y p y p * + sqrt ;
: i r 10 * floor ;
1
y p x p atan2
128 i 10 / ** floor
*
123.34 i *
t 2 / cos
r i * 10 /
* 100 *
-
t 2 / sin 20 *
+
+
cos 2 / .5 + 10 /
r +
10 * floor 10 /
-
dup 2 / 2dup + -rot
( GLSL shader by FabriceNeyret2 )
