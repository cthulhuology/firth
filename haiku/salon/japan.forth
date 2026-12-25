: ox x ;
: oy y ;
: x x 1.1 * ;
: y y 1.5 * 0.25 - ;
: x x t + .7 * sin y x min 1.3 * t + 1.1 * sin * dup * 10 / x + ;
: y y t + 1.1 * sin x .7 * sin * dup * y + ;
: clip x 0 > x 1 < * y 0 > * y 1 < * * ;
: iclip 1 1 clip - * ;
: sun ox 0.5 + oy * 4 pow ;

: tenth 10 / ;
: hundredth 100 / ;
: xor <> ;

: japan 
	1.0	
	x 5 tenth - dup * y 5 tenth - dup * + 7 hundredth > 
	dup
	; 

japan

 push push push

pop clip
pop clip
pop clip
