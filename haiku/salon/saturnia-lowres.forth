: x x 40 * floor 40 / ;
: x x y 3 * sin + ;
: y y x 3 * sin + ;
x y x sin y sin z*
2dup z* /
dup x / over y /
