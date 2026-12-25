( diablo sit in details )
: rotate dup sin swap cos z* ;
: ? dup * swap dup * + sqrt 1 - abs 48 ** ;
0
x y ?
1 x - y ? or
x 1 y - ? and
1 x - 1 y - ? and 2 /
.3
