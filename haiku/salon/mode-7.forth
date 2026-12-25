: texture t - 2 * floor swap
2 * + 2 mod floor 0 = ;
: z 1 y 2 * 1 - / ;
x z * z 2 / - y z * texture
z abs 0.3 * / y 0.5 < * dup dup
