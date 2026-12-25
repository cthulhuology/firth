: coloring 
  t + dup 2 mod 1 <
  swap dup 4 mod 2 <
  swap 8 mod 4 < ;
: z^2 2dup z* ;
: len dup * swap dup * + ;
: layer 
  push push push z^2 
  pop pop 2dup push push z+ 
  2dup len 4 <
  pop pop rot pop + ;
0 0 y 0.8 - 2.5 * x 0.5 - 2.5 * 0 layer layer layer layer layer
layer layer layer 
layer layer layer layer layer
layer layer layer 
layer layer layer layer layer
layer layer layer 
push drop  drop drop drop pop coloring
