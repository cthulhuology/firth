\ white(x)
: white dup dup ;
\ square(x)
: square dup * ;
\ len(x, y)
: len square swap square + sqrt ;
\ dist(x0, y0, x1, y1)
: dist rot - -rot swap - len ;
\ ball(x, y)
: ball x y dist dup * 1 - negate ;
\ cw(cx, sx, tx, cy, sy, ty)
: cw
  t * cos * + push
  t * sin * + pop
;
\ ccw(cx, sx, tx, cy, sy, ty)
: ccw
  t * sin * + push
  t * cos * + pop
;
0.2 0.2 1.4
0.4 0.2 1.7
cw ball

0.5 0.5 0.8
0.5 0.5 1.2
ccw ball

0.7 0.3 1.1
0.4 0.4 0.3
ccw ball
