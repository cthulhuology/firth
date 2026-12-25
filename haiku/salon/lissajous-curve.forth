: ^2 dup * ;
: len2 ^2 swap ^2 + sqrt ;
: isqrt 1 swap sqrt / ;
x 0.5 - 2 * 5 t * cos + 
y 0.5 - 2 * 3 t * sin +
len2 isqrt 2 t * sin 1 + * 
dup dup
