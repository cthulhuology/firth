: x x .5 - ;
: y y .5 - ;
: n 1 + 2 / ;
: f ( - ) x y t cos * + 25 * sin x t cos * y - 25 * sin * abs ;
: depth f ;
depth dup dup dup
