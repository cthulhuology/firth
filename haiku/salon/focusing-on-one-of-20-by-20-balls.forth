: m 20 ; \ max at 20 by 20 balls
: f ( transform function )
.5 - ( focus at center ) t
3 ( 3 seconds period ) / cos 
m ( max at m by m balls )
* 2 * pi * * cos 2 / .05 + ;
t cos .2 * x + ( variable x ) f
t sin .2 * y + f  + ( Red )
0 ( Green )
t cos 2 / .5 + ( Blue )
