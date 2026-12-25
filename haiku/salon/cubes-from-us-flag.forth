: br
  2dup dup *
  swap dup * + sqrt push \ sqrt((x0-x)**2+(y0-y)**2)
  swap atan2 pi 6 / + dup push \ theta
  over pi swap / 2 * mod pi rot / - abs push \ beta 
  dup cos r@ sin * 
  over sin pop cos * + push
  sin * pop / pop
  pop swap push > or pop ;
: b1 \ flag r0 alpha n x0 y0 -- flag' 
  y .1732 mod - swap x .10 mod - br ;
: b2 \ flag r0 alpha n x0 y0 -- flag' 
  y .0866 - .1732 mod .0866 + - swap x .05 - .10 mod .05 + - br ;
: same 0.06 pi 3 / 6 ;
: segments
  2dup pi -0.166 * < and push
  2dup pi 0.5 * > and push
  dup pi -0.166 * > swap 
  pi 0.5 * < and
  and pop pop
;
: cubes
  same 0.05 0.0666 b1 segments
  same 0.1 0.15 b2 segments
  push push push
  rot pop or
  rot pop or
  rot pop or
;
cubes
