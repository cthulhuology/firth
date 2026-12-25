: x x .5 - ;  : y y .5 - ;  : r x x * y y * + sqrt ;
: 2pi pi pi + ;  : a x y atan2 t 10 / +  2pi / 1 mod ;
a .1875 > a .3125 < *  a .9375 > a .0625 < +  +  \ red    light
a .4375 > a .5625 < *  a .9375 > a .0625 < +  +  \ green  light
a .6825 > a .8125 < *  a .9375 > a .0625 < +  +  \ blue   light
r .25 > r .30 < *   r .45 > r .50 < *   +        \ transparency
push + + 3 / dup dup pop
