\ Hey, upload your best Forth demos to
\ www.thesands.ru/forth-demotool/

: x x 200 * t .3 / 9 r@ - * - ;
: y y 20 * ;

: z1 r@ sin ;
: z2 r@ 0.29 / cos ;
: z3 r@ 0.31 / sin ;

: a1 z1 1.3 / * ;
: b1 1.1 / z1 * ;

: a2 z2 1.7 / * ;
: b2 1.9 / z2 * ;

: a3 z3 2.3 / * ;
: b3 z3 1.1 * / ;

8 push
0.1

: j
x a1 sin b1
x a2 sin b2
-
x a3 sin b3
+
y r@ -
- 0 max 1 min .1 **
r@ /
pop .44 - push
max
;

j j j j j j j j j j j j j

pop drop

.04 - 3 * sin .7 over - over 3 ** .6 min -rot -rot swap rot over +
