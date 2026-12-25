: p x 10 * dup floor - ;
: q y 10 * dup floor - ;
1 0 0 ( red )
p   q   + .5 - .5 <
p 1 q - + .5 - .5 < or
x .9 < or ( cut )
