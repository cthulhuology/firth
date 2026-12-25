\ {{ Add a wave by DarkstarAG
: x x ;
( : y x .5 - t cos y .5 * cos 2 / 1 + - * ; )
: y x t 3 / 1.57 4 / mod - 30 * 1 cos * cos 40 / y + ;
\ }} Add a wave

\ 中秋月朦朧
: x x .5 - ; : y y .5 - ; \ 座標原點移到中心
: r x x * y y * + sqrt ; \ x,y 點對應的 r
1 r - \ 中心亮 (值為 1) 外圍暗 (值為 0 及 負)
1.4 * \ 設定大小 (2 為全圓)
15 t 3 * sin 3 * - \ 動態值 (變化從 10 到 20)
pow dup .8 * \ 紅+綠＝黃 月
.3 \ 藍天
