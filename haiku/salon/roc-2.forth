\ ROC 字體
: x0 x .05 - ;
: y0 y .8 - ;

: pc x0 30 t 20 * cos 1 * +  * floor 
dup 2 + 6 / floor - ;
: pr y0 30 t 20 * cos 1 * +  * floor ;
: printrow 2 pc pow / floor 2 mod ;
: data
0 swap
dup 0 = 1885 * 0 z+
dup 1 = 1386 * 0 z+ 
dup 2 = 3150 * 0 z+ 
5 = 29671 * +
8 rot pow / floor 8 mod
;

: roc pr t 3 mod  floor data 
printrow ;


: 震幅 t 2 *  cos 30 *  40  -  ;

: y x t 1.5 / 10.2 3 / mod - 15 * 0.15 cos * cos 震幅 / y + 0.005 + ;
\ ( I1 旗桿左右移動 週期 2 秒
: x x t 2 / sin 2 + 8 / - ; \ )
: 桿 x 0 > x .02 < *
x .01 - 2 ** y .98 - 2 ** +
sqrt .02 < + ; 
\ ( I3 國旗上下升降 週期 8 秒
: y y t 1 / sin 2.5 + 8 / - ; \ )

: x x -.25 t 3.9 / .5 mod + cos  5.5 震幅 0.025 * +  * * ; \ 晃動X縮放 

: y y 4 * 1 - ;
: n 12 ; \ number of spikes 
: alpha pi 12  / ; \ half of spike angle
: x0 0.5 ;
: y0 0.5 ;
: r0 .3 ;
: theta x x0 - y y0 - atan2  pi + t 2 / + ;
: r x x0 - dup * y y0 - dup * + sqrt   ;
: beta theta pi n / 2 * mod pi n / - abs ;
: b r0 alpha sin  * alpha cos beta sin * beta cos alpha sin * + / ;
: offset t 0.25 mod  2 +  ;

b r > r .17 > and r .13 < or >r
r@ x 1 > or y 0 < or y 0.9 < and  y -0.9 > x 0 > and x 2 < and and y offset +  2.6 / .3  - x 1 > y 0 < or * - 桿 y 0.9 < and +  \ red
r>  桿  y 0.9 < and  +   \ green
y 0 > x 1 < and y 0.9 < and  y -0.9 > and  x 0 > and x 2 < and 桿 y 0.9 < and  + roc + \ blue
