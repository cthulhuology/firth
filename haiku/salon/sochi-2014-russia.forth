: width 22 ;
: v+ ( a b c d e f - a+b c+d e+f ) rot >r z+ rot r> + -rot ;
: v*k ( a b c k - ka kb kc ) dup >r 0 z* rot r> * -rot ;
: clip dup dup 0 >= swap 1 <= and * ;
: ring ( r0 g0 b0 r g b xc yc - r' g' b' ) 183 / 1 swap - y - 2 ** swap 275 / x - 2 ** + sqrt .12 - .001 - abs 80 * 3 ** 1 swap - clip v*k v+ ;
: , ( k x y - k' ) y width * 4 + floor = swap x width * floor = and - ;
 
1 1 1
-1 -1 0 64 77 ring
-1 -1 -1 136 77 ring
0 -1 -1 208 77 ring
0 0 -1 101 107 ring
-1 0 -1 171 107 ring

1
( c ) 4 24 , 4 23 , 4 22 , 5 24 , 5 22 ,
( o ) 7 23 , 8 24 , 8 22 , 9 23 ,
( 4 ) 11 24 , 11 23 , 12 23 , 13 24 , 13 23 , 13 22 ,
( u ) 15 24 , 15 23 , 16 22 , 17 24 , 17 23 , 17 22 ,
( 2 ) 4 8 , 5 8 , 5 7 , 4 6 , 4 5 , 5 5 ,
( 0 ) 8 8 , 7 7 , 9 7 , 7 6 , 9 6 , 8 5 ,
( 1 ) 12 8 , 11 7 , 12 7 , 12 6 , 12 5 ,
( 4 ) 14 8 , 16 8 , 14 7 , 16 7 , 15 6 , 16 6 , 16 5 ,
clip v*k t sin 1 + dup >r v*k

1 0 0 y 3 * floor dup >r 0 = v*k
0 0 1 r> dup >r 1 = v*k v+
1 1 1 r> 2 = v*k v+
1 r> - v*k v+
