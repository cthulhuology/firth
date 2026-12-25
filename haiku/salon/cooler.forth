( who able to draw Archimede's spiral ?
r = a
)
: q dup * ;
: x' x .5 - ; : y' y .5 - ;
: r x' q y' q + sqrt ;
: f 
y' x' atan2 ( get angle from x y )
r pi * t 6 / pi + sin * ( get curve length from center to x,y )
5 * sin + 100 * t 30 * + sin ( make some magic :D )
1 + 2 / ( normalize to color range )
;
f
