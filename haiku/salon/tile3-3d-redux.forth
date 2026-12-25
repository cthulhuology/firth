: f ( N - k )
dup >r dup >r
x pi * * tan
y pi * r> * tan atan2 cos 1 + 2 / r> sqrt /
+ ;

: tile 0 3 f 9 f 27 f ;
0 tile 1
