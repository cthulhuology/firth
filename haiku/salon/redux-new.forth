: x x 1.1 * ;
( x倍率縮放 )
: y y 1.5 * 0.25 - ;
( y倍率縮放,偏移 )
: y x t 5 / 50 mod - 5 * 0.5 cos * cos 20 / y + ;
( 挪威,speed,_,週期震幅,y位移 )
x 0.35 < x 0.45 > or y 0.45 < y 0.55 > or and
( x:0.35以下0.45以上，且y:0.45以下0.55以上 )
x 0.3 > x 0.5 < and y 0.4 > y 0.6 < and or 

( x:0.3~0.5或y:0.4~0.6 )
over over and
swap
( 藍綠stack交換 )
y 0.05 > y 0.95 < and
