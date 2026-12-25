: b \ r0 alpha n theta x0 y0 -- flag 
y - swap x - 2dup dup *
swap dup * + sqrt push \ sqrt((x0-x)**2+(y0-y)**2)
swap atan2 + \ theta
over pi swap / 2 * mod pi rot / - abs push \ beta 
dup cos pop dup push sin * 
over sin pop cos * + push
sin * pop / pop > ;
: star1 0.18 pi 6 / 3 0 0.5 0.5 b
;
: star2 0.12 pi 6 / 3 0 0.5 0.5 b
;
: star3 0.18 pi 6 / 3 pi 0.5 0.5 b
;
: star4 0.12 pi 6 / 3 pi 0.5 0.5 b
;
: mask star1 not star2 or 
star3 not star4 or and 
y 0.1 > y 0.25 < and not and 
y 0.75 > y 0.9 < and not and ;
mask mask 1
