: g dup x pi * * cos abs .992 >
  swap  y pi * * cos abs .992 >
  or ; 19 g
: f ( n y -- ) swap 2dup 19 /
  > -rot 1 + 19 / < and ;
: h ( y -- ) y f or ; 0 h 18 h
: v ( x -- ) x f or ; 0 v 18 v
: p ( x y -- )
  y f swap x f and or ; \ 3 5 p
: h ( x y n -- ) swap ( x n y )
  y over 19 / > ( x n y f )
  y rot 1 + 19 / < and ( x n f )
  -rot ( x f n ) >r ( f x ) 
  x over 19 / > ( f x f ) x rot
  r> + 19 / < ( f f f )
  and and or ;
: v ( x y n -- ) rot ( y n x )
  x over 19 / > ( y n x f )
  x rot 1 + 19 / < and ( y n f )
  -rot ( y f n ) >r ( f y )
  y over 19 / > ( f x f ) y rot
  r> + 19 / < ( f f f )
  and and or ;
: 中 3 7 13 h  3 13 13 h
  3 8  6 v 15  8  6 v 9 2 15 v ; 
: 文 9 13 4 v 2 13 15 h
  3 9 p 4 10 p 5 11 p 6 9 p
  7 8 p 8 7 p 9 6 p 10 5 p
  11 4 2 h 13 3 2 h 15 2 2 h
  13 11 2 v 12 9 2 v 11 8 p
  10 7 p 2 2 2 h 4 3 2 h 6 4 2 h
  8 5 p ;
  0 文 dup
