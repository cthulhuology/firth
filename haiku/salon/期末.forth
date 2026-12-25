
\ 參考Eye - DarkstarAG
\ 參考Up and to the Right haiku - adg
\ 參考Audio 6 - Anonymous

: sq t * cos 0 > ;

8 sq .8 * 
4 sq .5 * +
2 sq .3 * +
1 sq .2 * +
.1 + 

: ' .5 - 1 * ;
: ^2 dup * ;
: r^2 x ' ^2 y ' ^2 + ^2 ;
r^2 dup y .5 - * 65 * cos swap 2< *

: f 80 * floor 
1 / ; x f y f 
max t cos abs mod
