( Facebook login added to
www.thesands.ru/forth-demotool )
6 push
0
: l
r@ t + 2 * cos
y t 2 / sin 9 / + .6 - r@ * 5 * 2 +
-
x t 9 / cos 7 / + 2 / r@ * 5 *
dup push sin pop 3 / sin +
- 0 max .1 **
r@ /
pop .2 - push
max
;
: j l l l l l ;
j j j j j
pop drop
