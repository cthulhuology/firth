: s .2 ;
: c t * 1 mod 2 s - * 1 s - -
  dup 0 > 2 * 1 - * 0.01 + ;
: x c 1 s 2 * - * s + x - ;
: y c 1 s 2 * - * s + y - ;
: r x dup * swap y dup * + sqrt ;
: b r s < ;
.25 .33 b .1 .3 b .2 .44 b
.31 .25 b .29 .34 b or .8 .5 b or
