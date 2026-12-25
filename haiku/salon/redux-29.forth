\ 參考自彩虹雨 part 2 - 黃綺萱
\ 及星際透視鐘 - 陳爽
: 繁星
x y ** 900 * sin t sqrt 100 / *
31  swap * dup  swap floor  -
1000 * 999 -  0 max
;

: r y dup * x x  * +  3 **  ; \ 彩虹半徑

r 0.6 繁星 + < r 0.5 繁星 - > r 0.35 繁星 + < r 0.3 繁星 + > and or and 
r 0.55 繁星 t * + < r 0.4 繁星 + > and
r 0.45 繁星 + < r 0.3 繁星 + > 繁星 + and 



