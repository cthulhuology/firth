: b dup 1 6 / > swap 5 6 / < and ;
: box x b y b and ;
: f dup 1 3 / < swap 2 3 / > or ;
: frame x f y f or ;
: mid box frame and ;
box mid frame
