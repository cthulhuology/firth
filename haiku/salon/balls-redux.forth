: t t * sin .38 * - .5 - ;
: b x over t y rot dup + t dup * swap dup * + sqrt .07 < ;
: b0 1.0 b ; : b1 1.1 b ; : b2 1.2 b ; : b3 1.3 b ; : b4 1.4 b ; : b5 1.5 b ; : b6 1.6 b ; : b7 1.7 b ; : b8 1.8 b ;
b0 b1 b4 b7       b3
2 /                  + + + + 
b0 b5       b2 b3 b4 
2 / swap 2 / rot 2 / + + + + B8 + 
b3 b5 b6 b7          + + +
x .5 - abs .45 < .2 + y .5 - abs .45 < .2 + *
