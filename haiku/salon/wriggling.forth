: s dup * ; : o .5 - 2 * t sin rot * + s ; : q o s ;
.12 x q s s s .21 y q + \ R
.02 y q .23 x q - abs \ G
x o y o + sqrt dup >r .1 - \ B
r> .5 t sin .45 * + < \ object
x .5 - 2 * s y .5 - 2 * s + sqrt .4 - 
