: z ( complex number in polar form )
x 1.15 - 1.7 *
y .3 - 1.7 *
2dup dup * swap dup * + sqrt -rot
atan2
;
: fix pi + 2 pi * mod pi - ;
: *_ -rot + -rot * swap fix ;
: /_ -rot swap - -rot / swap fix ;

z 2.3 1.4 *_
z -1.3 2.5 *_
/_

fix abs pi /
swap abs
over .5 swap /
