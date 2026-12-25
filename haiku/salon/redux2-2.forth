: p0  x y +  1 >  x     y   <  *      ;
: p1  x y +  1 <  x     y   <  *      ;
: p2  x      y >  x y + 1.5 >  *      ;
: p3  x      y >  x y + 1.5 <
      x y +  1 >  x y - .5  <  * * *  ;
: p4  y    .25 >  x     y   >
      x y +  1 <               * *    ;
: p5  y    .25 <  x     y   >
      x y - .5 <               * *    ;
: p6  x y - .5 >                      ;
: 七巧板
     p1    p3    p5 p6     + + +
  p0 p1       p4    p6 2 / + + +
        p2    p4 p5        + + 
; 七巧板
