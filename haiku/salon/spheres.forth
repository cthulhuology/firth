\ Memory:
\ 0 1 2 | 3  4  5 | 6 | 7 8 9 | 10   11 12 13 | 14   15
\ x y z |dx dy dz |est|  sdf  | dist cx cy cz | hash
\ pos
mx 4 * 2 - 0 ! 
my 4 * 2 - 1 ! 
0 2 !

\ dir
\ screen is -.5 <-> .5 along x/y camera is at <0,0,-.5> 
x .5 - 2 **
y .5 - 2 ** +
  .5   2 ** +
sqrt 1 swap / \ Normalization factor. 
dup dup 
x .5 - * 3 !
y .5 - * 4 !
  .5   * 5 !


0 10 !
0 11 !
0 12 !
0 13 !

: sdf
0 @
  1 mod .5 -
2 **

1 @
  1 mod .5 - 
2 **

2 @ 
  t +
  1 mod .5 - 
2 ** 

+ + sqrt 
.15 -

dup
6 !
10 @ + 10 !
;

: step
sdf
6 @ dup dup
3 @ * 0 @ + 0 !
4 @ * 1 @ + 1 !
5 @ * 2 @ + 2 !
;

step step step step step
step step step step step
step step step step step


\ hash the resulting sphere.
0 @ floor 12.1031 * 
1 @ floor 33.1010 * 
2 @ t + floor 57.9323 *
+ + sin 1 mod
100 * floor
14 !


6 @ 0.005 > if 0 else 
  1 10 @ 14 @ sin .5 * 1.5 + ** /

  0 @ 1 mod .5 - 3 @ *
  1 @ 1 mod .5 - 4 @ * +
  2 @ t + 1 mod .5 - 5 @ * +
  2 ** 10 * t 14 @ + .3 *  sin *

  6 @ 1000 * t 14 @ + .5 * sin *  
  +
  +  
 then 
6 !
\ color the resulting position
14 @
dup dup
sin .5 * .5 + 6 @ * rot
2 + sin .5 * .5 + 6 @ * rot
4 + sin .5 * .5 + 6 @ * 
