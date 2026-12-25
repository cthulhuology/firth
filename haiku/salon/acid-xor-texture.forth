x 256 * floor 0 !
y 256 * floor 1 !
: fr dup floor - ;
t pi / fr 2 !
: 2m 2 mod ;
: /f / floor ;
: s 6.283185307179586 * sin 1 + 2 / ;
: p ( a l -- ) >r
  0 @ r@ /f 2m
  1 @ r@ /f 2m
  + 2m r> *
;
0 @ 2m
1 @ 2m
+ 2m
2 p + 4 p + 8 p + 16 p + 32 p + 64 p + 128 p +
256 / 3 !
3 @ 2 @ + s 
3 @ 2 @ + 0.333333 + s
3 @ 2 @ + 0.666666 + s
