: br
  - 2dup dup *
  swap dup * + sqrt push \ sqrt((x0-x)**2+(y0-y)**2)
  swap atan2 t + \ theta
  over pi swap / 2 * mod pi rot / - abs push \ beta 
  dup cos r@ sin * 
  over sin pop cos *  + push
  sin * pop / pop > or ;
: b1 \ flag r0 alpha n x0 y0 -- flag' 
  y .1 mod - swap x .08 mod br ;
: b2 \ flag r0 alpha n x0 y0 -- flag' 
  y .05 - .1 mod .05 + - swap x .05 - .08 mod .05 + br ;
: same 0.025 pi 10 / 5 ;
: stars
  same 0.05 0.03 b1 .5 x > and .5 y < and
  same 0.09 0.08 b2 .45 x > and .55 y < and 
            .05 x < and .95 y > and
  or
;
stars
x 0.5 > y 6 13 / < or over or
x 0.5 > y 6 13 / < or y 13 * t + 2 mod 1 > and rot or
x 0.5 < y 6 13 / > and y 13 * t + 2 mod 1 > or
