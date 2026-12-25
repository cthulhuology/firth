: 平移放大 ( 舊值 位置 倍數 -- 新值 ) >r - r> * ;
: x ( -- x新值 ) x .5 2.4 平移放大 ;
\ x 改以 .5 為中心 並放大 2.4 倍
\ x 範圍 從 0 到 1 變為 (0-.5)*2.4 到 (1-.5)*2.4
: y ( -- y新值 ) y .75 2.8 平移放大 ;
\ y 改以 .7 為中心 並放大 2.4 倍
\ y 範圍 從 0 到 1 變為 (0-.7)*2.4 到 (1-.7)*2.4
: dot ( x y -- r*r ) dup * swap dup * + ;
: l
dup -0.04 *
r> r>
2dup * 2 * x + >r
2dup z* drop y + r>
2dup >r >r dot
+ abs
rot min swap
rot over 1.32457 * t +
r> r> 2dup >r >r
rot
dup cos -2 * swap sin -2 *
z+ dot
min
-rot 1 +
;
y x >r >r
4 4 t .05 * sin 5 * .1 +
l l l l l l l l l
drop
log 8 / negate
swap log 8 / negate
swap dup >r 2 **
over 3 ** + r> 1.7 **
1 r> - .04 ** * .2 ** r> drop
x x * y .4 + dup * + sqrt 1.5 swap - 1.5 *
( based on shader by Guil )
