: to 2dup 2dup >r >r >r >r ;
: vec
rot - negate -rot - / ( k )
x r> - over * r> + y - 0 < swap
.0039 over / x r> - + over * swap .0039 * abs + r> + y - 0 < -
;
: cut
rot 2dup min y < -rot max y > *
-rot 2dup min x < -rot max x > *
* * +
;
0
( x1 y1 x2 y2 )
.5 .9 to .63 .66 vec
.5 .91 .64 .66 cut
.63 .66 to .9 .6 vec
.63 .66 .91 .6 cut
.9 .6 to .72 .37 vec
.9 .6 .72 .37 cut
.72 .37 to .75 .09 vec
.72 .37 .76 .1 cut
.75 .1 to .49 .2 vec
.75 .1 .49 .2 cut
.51 .2 to .25 .1 vec
.51 .2 .25 .1 cut
.28 .37 to .25 .09 vec
.28 .37 .24 .1 cut
.1 .6 to .28 .37 vec
.1 .6 .28 .37 cut
.37 .66 to .1 .6 vec
.37 .66 .09 .6 cut
.5 .9 to .37 .66 vec
.5 .91 .36 .66 cut
