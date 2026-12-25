: s swap ; : 亮 ( x y -- p )
  s x s - 2 ** s y s - 2 **
  + sqrt 0.02 s / ;
.5 .45 亮 .35 .6 亮 .65 .6 亮
+ 1 t - 5 / dup floor - *
