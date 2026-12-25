: x x .5 - 4 * ;
: y y .6 - 4 * ;
: dot dup * swap dup * + ;
: l
dup +0.0001 *
r> r>
2dup * 2 * x - >r
2dup z* drop y + r>
2dup >r >r dot
+ abs
rot min swap
rot over 1 - t *
r> r> 2dup >r >r 
rot
dup tan -1 * swap sin -1 *
z+ dot
min
-rot 0.4 +
;
y x >r >r
2 1 1 l l l l l l l l l l l
drop
log 10 / negate 
swap log 10 / negate 
dup >r 1 *
0.1 ** + r>
r> r> drop drop

(From Emerald Necklace - Manwe)
