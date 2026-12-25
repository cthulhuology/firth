: z^2 2dup z* ;
: layer push push z^2 pop pop 2dup push push z+ pop pop ;
: many layer layer layer layer layer layer layer layer layer layer ;
: len dup * swap dup * + ;
: x2 t sin 0.001 + x * 0.5 + ;
: y2 t sin 0.001 + y * 0.5 + ;
: mant y2 0.7 - 3 * x2 0.5 - 3 * many drop drop len dup 1 < * ;
0 0 mant
0.1 0.1 mant
0.2 0.2 mant
