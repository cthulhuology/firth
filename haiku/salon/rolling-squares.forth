: x x .5 - ;  : y y .5 - ; \ origin moved to center .5,.5
: box0 ( v -- box0 ) \ .4*.4 square of rolling speed v/2/pi
  t *
  dup  cos .29 *  x -  abs  .2 <
  swap sin .29 *  y -  abs  .2 <  and ;
: box ( R G B r g b v -- R-R*box0+r*box0 G-G*box0+g*box0 B-B*box0+b*box0 )
  box0    ( R G B r g b box0 ) 0 ! ( R G B r g b )
  0 @ *   ( R G B r g b*box0 ) 1 ! ( R G B r g )
  0 @ *   ( R G B r g*box0 )   2 ! ( R G B r )
  0 @ *   ( R G B r*box0 )     3 ! ( R G B )
  1 0 @ - ( R G B 1-box0 )     0 ! ( R G B )
  0 @ *   ( R G B-B*box0 )   1 @ + ( R G B-B*box0+b*box0 ) >r
  0 @ *   ( R G-G*box0 )     2 @ + ( R G-G*box0+g*box0 )   >r
  0 @ *   ( R-R*box0 )       3 @ + ( R-R*box0+r*box0 )
  r> ( R-R*box0+r*box0 G-box0+g*box0 )
  r> ( R-box0+r*box0 G-box0+g*box0 B-box0+b*box0 ) ;
.3 0. 0. \ back ground
0. 0. 0. 1.0 box
0. 1. 0. 1.2 box
1. 1. 0. 1.4 box
0. 0. 1. 1.6 box
1. 0. 1. 1.8 box
0. 1. 1. 2.0 box
1. 1. 1. 2.2 box
1. .5 0. 2.4 box
.5 .5 .5 2.6 box
