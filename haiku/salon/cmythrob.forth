: x x .5 - t 5 * sin 5 / + ;
: y y .5 - t 5 * cos 5 / + ;
: 1- 1 swap - ;
: rgb ( c m y k -- r g b )
  1-
  swap 1- over * push
  swap 1- over * push
  swap 1- over * push
  drop
  pop pop pop ;

: sqr dup * ;
: d y - sqr swap x - sqr + sqrt ;
: fr dup .05 < if .01 + else dup .75 > if .01 - else random .5 - 10 / + then then ;
0 @ 0 = if 0.3 else 0 @ fr then 0 !
1 @ 0 = if 0.3 else 1 @ fr then 1 !
2 @ 0 = if 0.3 else 2 @ fr then 2 !
: c1 -.2 .2 d 0 @ < ;
: c2 .2 .2 d 1 @ < ;
: c3 0 -.2 d 2 @ < ;
c1
c2
c3
c1 c2 or c3 or not 0.7 *
rgb 1
