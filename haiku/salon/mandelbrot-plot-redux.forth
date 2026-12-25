: q / sin 2 / .5 + ;
: coloring 
  t +  dup 1 q
  swap dup 2 q
  swap     4 q ;
: z^2 2dup z* ;
: len dup * swap dup * + ;
: layer 
  push push push z^2 
  pop pop 2dup push push z+ 
  2dup len 4 <
  pop pop rot pop + ;
0 0 y 0.5 - 4 * x 0.5 - 4 * 0 layer layer layer layer layer
layer layer layer 
push drop  drop drop drop pop coloring
