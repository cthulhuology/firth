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
: round 0.5 + floor ;


: spike
	x 25 hundredth - y 75 hundredth - atan2
	60 tenth * pi / dup round - abs 16 hundredth * ( star )
	x 25 hundredth - dup * y 75 hundredth - dup * +
	sqrt + 20 hundredth 
	< ;

: box
	x 5 tenth < y 5 tenth > and 
;

: taiwan 
  box 1 swap - spike +
  spike
  box
;

taiwan
 push push push

pop clip ox oy + 4 / +
pop clip ox oy + 3 / +
pop clip ox oy + 2 / +
