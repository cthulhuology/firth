: d t 20 mod ; : xo x .5 - ; : yo y .5 - ; 
: x yo ; : y xo ;
: a x y atan2 d 10 / pi * - 2 pi * mod ;
: p a swap pi 10 / * ;
: > p > ; : < p < ;
1 >  4 <  and
1 >  2 <  and  3 >  5 < and or
0 > 1 <  and 3 >  4 <  and  or



