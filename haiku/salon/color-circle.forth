: x x .5 - ; : y y .5 - ; \ 原點
: r x x * y y * + sqrt ;  \ 距離
r .3 >                \ R 紅圓框
x .07 - y / abs 1 r - * \ G 綠光
.6 r - r .2 < *         \ B 藍圓
r .5 <                \ 透視彩圓
