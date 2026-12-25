: h sin 43758.5453 * dup floor - ;
: b
2dup 2dup
183.3 * swap 269.5 * + h -rot
311.7 * swap 127.1 * + h
y - dup * swap x - dup * + sqrt
r>
2dup
> dup 1 - abs >r >r >r
t x - cos *
t y - sin *
r> r> * swap r> * + >r
1 +
;
: a 1 + 0 b b b drop ;
1000 >r
-1 a a a a drop
r> 256 * cos
dup 7 ** over .2 **
