: n 1 + 2 / ;
: x .5 y .5 min - .1 y 12 * t .8 * + cos n + x - / sin 3 / ;
: k 42 ;
: s t 2 * sin 2 / -0.15 + ;
: f sin x k * sin x k 13 / * tan * * s + 100 pow ;
t 3 * y k * + f
x 7 * 2.9 + cos 1 + sqrt 3 pow
