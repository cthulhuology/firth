: b \ r0 alpha n x0 y0 -- flag 
y - swap x - 2dup dup *
swap dup * + sqrt push \ sqrt((x0-x)**2+(y0-y)**2)
swap atan2 pi 32 / + \ theta
over pi swap / 2 * mod pi rot / - abs push \ beta 
dup cos pop dup push sin * 
over sin pop cos * + push
sin * pop / pop > ;
: star1 0.16 pi 32 / 32 0.5 0.5 b
;
: star2 0.13 pi 32 / 32 0.5 0.5 b
;
y 0.33 > y 0.66 < and 
star1 not and star2 or dup
star1 not
