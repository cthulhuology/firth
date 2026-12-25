: light_point ( x y -- p )
  swap x swap - 2 **
  swap y swap - 2 **
  + sqrt 0.02 swap /
;
0.35 0.5 light_point
0.65 0.5 light_point
+ 1 t - 5 / dup floor - *
