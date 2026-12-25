: y x t 2 / 10.2 3 / mod - 15 * 0.15 cos * cos 20 / y + 0.005 + ; \ 波浪速度
: n 12 ; \ number of spikes
: alpha pi 10 / ; \ 三角數量
: x0 0.25 ; \ 白日x座標 )
: y0 0.75 ; \ 白日y座標
: r0 0.15 ;  \ 三角形大小
: theta x x0 - y y0 - atan2 pi + ; \ 白日圖形變化
: r x x0 - dup * y y0 - dup * + sqrt ; \ 白日圖形位置與變化
: beta theta pi n / 2 * mod pi n / - abs ; \ 三角形數量
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; \ 三角形尖端

x 0.5 > y 0.5 > y 0.99 < and and y 0.025 > y 0.5 < and or
b r > r 0.1 > and r 0.09 < or or 
\ 太陽圖形 + 紅色
b r > r 0.1 > and r 0.09 < or \ 綠
x 0.5 < y 0.5 > y 0.995 < and and \ 藍
