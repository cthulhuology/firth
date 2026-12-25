: x x 0.5 - ;
: y y 0.5 - ;
: 中心x t sin tan 3 / ;
: 中心y t sin cos 3 / .25 - ; \大圓
: r x 中心x - 2 ** y 中心y - 2 ** + sqrt ; \小圓
: r2 x 中心x .25 - .25 + - 2 ** y 中心y - 2 ** + sqrt ;
r .5 <
r2 .5 <
r .5 < r .25 > and
