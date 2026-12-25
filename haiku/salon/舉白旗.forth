\ WASD

: f t pi 2 * mod ;
: xf x 8 * ;
: w .025 ;
: y xf f + sin w * y + ; \ 飄飄

0 @ 5 button dt * 1 button dt * - + .5 min .01 max 0 ! \ AD鍵(左右移動)

1 @ 2 button dt * 3 button dt * - + .68 min 0.2 max 1 ! \ WS鍵(上下移動)

: pole 0 @ x .01 - > 0 @ x .01 + < and y .95 < and ; \ 旗竿

: flag 0 @ x -.01 + < 0 @ x .01 + .4 - > and 1 @ y .25 - > 1 @ y  < and and ; \ 旗子

flag
flag
flag
pole flag or
