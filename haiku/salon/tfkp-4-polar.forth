: z ( complex number in polar form x = module, y = arg )
x .4 - 9 *
y .4 - 9 *
2dup dup * swap dup * + sqrt -rot
atan2
;
: *_ ( multiply two complex numbers ) -rot + -rot * swap ;
: /_ ( divide two complex numbers ) -rot swap - -rot / swap ;
: ^_ ( raise a complex number to a real power ) rot over ** -rot * ;

z
x 6 * sin
^_
2 /
z
2 * swap 2 * *_
3 /
y 9 * cos 2 +
^_
2 /
z sin swap cos
^_

( color correction )
rot 500 / .5 + -rot
over 2 / +
swap
1 swap /
