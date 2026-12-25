: better-line
rot dup >r - -rot swap dup >r - /
dup r> * r> -
x + over y * - abs swap 2 ** 1 + sqrt /
112 * 1 swap -
;
: x1 t 3.1 / sin abs ;
: y1 t 1.7 / sin abs ;
: x2 t 2.3 / cos abs ;
: y2 t 1.9 / cos abs ;
1 1 1
y1 x1 y2 x2 better-line
