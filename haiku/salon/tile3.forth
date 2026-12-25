: f ( N - k )
dup >r dup >r
x pi * * tan
y pi * r> * tan 2dup z* t sin t sin exp z* atan2 cos 1 + 2 / r> /
+ ;

: tile 0 4 f 8 f 16 f 32 f 64 f 128 f 256 f 2 * ;
0 tile 1
