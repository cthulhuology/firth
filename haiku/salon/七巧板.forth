: p1 x y + 1 > x y - 0 < and ;
: p2 x y + 1 < x y - 0 < and ;
: p3 x y - 0 > x y + 1.5 > and ;
: p4 x y - 0 > x y + 1.5 < and x y - .5 < and
  x y + 1 > and ;
: p5 y .25 > x y - 0 > and x y + 1 < and ;
: p6  y .25 < x y - 0 > and x y - .5 < and ;
: p7 x y - .5 > ;
: 七巧板
   p2    p4    p6 + + p7 +
p1 p2       p5    + + p7 2 / +
      p3    p5 p6 + + ;
七巧板
