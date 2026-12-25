: x x 0.5 - ;
: y y 0.5 - ;
y x atan2
x x * y y * + sqrt 10 * +  t 10 mod - abs 1 - 1 mod
y x atan2 2 *
x x * y y * + sqrt 7 * +  t 10 mod - abs 1 - 1 mod
y x atan2 3 *
x x * y y * + sqrt 5 * +  t 10 mod - abs 1 - 1 mod
over z*
x * swap y * x t * sin * t y * cos
2dup z* -rot 2 * -rot 3 * -rot
