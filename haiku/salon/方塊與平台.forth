\ 記憶體位址 memory address.
: _0 0 ; 
: _1 1 ;
: _2 2 ;
: _3 3 ;
: _4 4 ;

: a 1 button dt .5 * * ; \ A鍵 +值
: d 5 button dt .5 * * ; \ D鍵 -值
: w 2 button 1.25 dt * * ; \ W鍵
: x_limit .05 max .95 min ;
: y_limit _4 @ max .95 min ;

\ 碰撞判斷
_0 @ _2 @ .25 + < _0 @ _2 @ .25 - > and if .25 _4 ! else .05 _4 ! then \ x軸(站在平台上)
_1 @ .1 < if .05 _4 ! then \ y軸

d a -  _0 @ + x_limit _0 ! \ x軸邊界限制
w dt .5 * - _1 @ + y_limit _1 ! \ x軸重力

dt .1 *  _2 @ + _2 ! \ 綠色平台向右移動
_2 @ 1.25 > if -.25 _2 ! then \ 綠色平台回到場地

\ RGB
x _0 @ .05 + < x _0 @ .05 - > and y _1 @ .05 + < y _1 @ .05 - > and and \ 紅色方塊

x _2 @ .25 + < x _2 @ .25 - > and y .2 < y .1 > and and \ 綠色平台
