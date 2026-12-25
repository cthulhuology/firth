( How to add rotation to any haiku: )
: ^2 dup * ;
: r ( x y - r ) ^2 swap ^2 + sqrt ;
: fade x t 1.1 * cos - y t 1.3 * sin - r .1 + t 5 / sin 1 + 2 / 5 * pow ;
: x' t cos x .5 - * t sin y .5 - * - ;
: y' t sin x .5 - * t cos y .5 - * + ;
: x x' .5 + fade * ; : y y' .5 + fade * ;

: d dup ;
: m 0.4 * 0.5 + - ;
: a y - abs 0.1 < x ;
: r t swap / d floor - 1.96 * 0.98 - d 0 > 2 * 1 - * 0.01 + ;
: e 2.9 r 0.94 * 0.03 + ;
: f 3.7 r ;
: p f 0.9 * 0.1 + d t ;
e x - d * f y - d * + sqrt 0.02 <
p 3 * sin m e * - a 0.03 < *
p 2 * cos m 1 e - * - a 0.97 > *
+ 
