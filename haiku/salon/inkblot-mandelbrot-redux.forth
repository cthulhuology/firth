: z^2 2dup z* ;
: layer push push z^2 pop pop 2dup push push z+ pop pop ;
: many layer layer layer layer layer layer layer layer layer layer ;
: len dup * swap dup * + ;
: mant y 0.7 - 8
 * x 0.5 - 9 * many drop drop len dup 1 < * ;
0 0 mant
0.1 0.1 mant
0.2 0.2 mant
