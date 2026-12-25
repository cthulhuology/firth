( How to add rotation to any haiku: )
: ^2 dup * ;
: r ( x y - r ) ^2 swap ^2 + sqrt ; 
: fade x t 1.1 * cos - y t 1.3 * sin - r 1.1 + t 5 / sin 1 + 2 / 100 * pow ;
: x' t cos x .5 - * t sin y .5 - * - ;
: y' t sin x .5 - * t cos y .5 - * + ;
: x x' .5 + fade * ; : y y' .5 + fade * ;

: z
x .5 -
y .5 -
( complex number in polar form )
2dup dup * swap dup * + sqrt -rot
swap atan2
;
: 2pi 2 pi * ;
: fix ( angle ) abs 2pi mod pi - ;
: norm pi / ;
: *_ ( multiply two complex numbers ) -rot + -rot * swap fix ;
: /_ ( divide two complex numbers ) -rot swap - -rot / swap ;
: ^_ ( raise a complex number to a real power ) rot over ** -rot * ;

z
z 1 4 *_
/_
t -

5 ^_ ( number of rays )

fix 1 swap - norm
swap drop

( color correction )
dup sqrt 2dup + abs .6 *
