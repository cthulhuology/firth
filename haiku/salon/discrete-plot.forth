: w 128 ;
: px w * floor ;
: point ( x y - ) y px = >r x px = r> * ;
: hline ( y:0..W-1 - ) y px = ;
: vline ( x:0..W-1 - ) x px = ;

: tsin t 2 / sin 1 + 2 / px ;
: tcos t 2 / cos 1 + 2 / px ;

tsin hline
tcos vline
tsin tcos point
