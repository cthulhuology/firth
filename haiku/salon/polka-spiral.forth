: s 0.5 - dup * ;
: dist x s y s + sqrt ;
1
x 0.5 - y 0.5 - atan2 dist t 2 * sin 8 * * + 5 * sin 0.5 + dup
