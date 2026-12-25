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


: stripe
	y 4100 hundredth * sin 0.0 < ;
: star 
	x 71 * sin  9 tenth > y 54 * sin  9 tenth > and
	x 71 * sin -9 tenth < y 54 * sin -9 tenth < and
	or ;
: stripes 1.0 stripe stripe ;
: stars star star 1.0 ;
: usa
	x 5 tenth > 
	y 46 hundredth < or
      dup  stripes push push over * swap pop over * swap pop swap *
      push push push
     1 swap -
     stars push push over * swap pop over * swap pop swap *
     ( add 3 )
    pop swap push swap push +
    pop pop pop swap push +
    pop pop + 
;

usa

 push push push

pop clip ox oy * 3 / +
pop clip oy 3 / +
pop clip ox 3 / +
