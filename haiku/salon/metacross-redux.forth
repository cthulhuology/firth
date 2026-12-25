( f = sin[x/|y| — y/|x|] )
: k 10 ;
: x' x .5 - k / ;
: y' y .5 - k / ;
: part ( x y - f )
abs / 0.8 pow ;
: f ( k - q ) x' y' part y' x' part - t 1 mod * * 1 mod ;
t 7 * sin f
