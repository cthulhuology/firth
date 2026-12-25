: d x .25 - dup * y .5 - dup * + ; 
: w t 3 * cos  2.5 - ;
: v t 2 * sin 3.5 - ;
d 25  w * x * * cos d 17 v * y * * sin
d v * w * cos
