: x' x   sin   mx - ;
: y' y   sin   my - ;
: 格狀 x' y' +  sqrt ;
: xor + abs 2 mod ;  \ 十字格線
: b / floor 2 mod ;  \ 格線間距
: m 256 * floor ;
: a dup rot swap b -rot b xor ;

: w dup
x' y' atan2 pi / 512 * t 100 * + 256 mod
128 格狀 / t 500 * + 256 mod

rot a *  ;
1 w 2 w 4 w 8 w 16 w 32 w 64 w 128 w
 + + + + + + + 256 / 格狀 * dup dup   tan *
