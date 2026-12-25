\ Based on: Flag of KMD - 陳爽

: x x ;
( : y x .5 - t cos y .5 * cos 2 / 1 + - * ; )
: y x 2 / t 3 / 1.57 4 / mod - 30 * 1 cos * cos 40 / y + .1 + ;

: x x 2 * ; : y y 2 * 1 -  ;
: n 12 ; \ 三角形個數
: alpha pi 10 / ; \ 三角形的角度
: x0 0.5 ; \ x中心點
: y0 0.5 ; \ y中心點
: r0 0.3 ; \ 三角的大小
: theta x x0 - y y0 - atan2 pi + ; \ 三角形
: r x x0 - dup * y y0 - dup * + sqrt ; \ 圓
: beta theta pi n / 2 * mod pi n / - abs ; \ 三角形範圍
: b r0 alpha sin * alpha cos beta sin * beta cos alpha sin * + / ; \ 三角形座標

: a x .15 mod ;
y 0 < x 1 > or b r > r .17 > and r .1 < or or 
b r > r .17 > and r .1 < or
y 0 > x 1 < and 
y a mod 200 * tan x * 100 *
