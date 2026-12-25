: range 1.5 ;
: radius 5.2 ;
: sharpness 5 t 5.1 / sin + ;
: disk y - dup * swap x - dup * + sqrt .1 ** -1 * 1 + radius * 0 max 1 min sharpness pow ;
: move t * + range mod range 2 / - abs range 4 / - .5 + ;

 .1 .11 move  .4 -.21 move disk
1.2 .13 move -.5  .17 move disk
-.3 .16 move  .6 -.27 move disk
-.7 .19 move -.8  .23 move disk

+ + +
1
t 3 / sin .5 - 0 max 3 * + \ glass
min

dup
-1 * 1 + 18 ** 3 / swap
.963 - abs -1 * 1 +
20 **
+

dup 3 ** over .1 ** -rot \ colours
