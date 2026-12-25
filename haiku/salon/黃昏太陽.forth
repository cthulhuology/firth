: x x mx .005 - - ;
: y y my .04 - - ;
: p 30 * 0.1 - ;
: r x p x  * y y * p + sqrt ;
: i r 10 * floor ;
2
y p x p atan2
128 i 10 / ** floor
*
123.34 i *
t 2 / sin 
r i * 10 /
* 10 *
-
t 2 / sin 20 *
+
+
cos 2 / 0.1 + 50 /
r +
10 * floor 12 /
-
dup 2 / 2dup ** -rot
