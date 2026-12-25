: b \ r0 alpha n x0 y0 -- flag 
y - swap x - 2dup dup *
swap dup * + sqrt push \ sqrt((x0-x)**2+(y0-y)**2)
swap atan2 pi 32 / + \ theta
over pi swap / 2 * mod pi rot / - abs push \ beta 
dup cos pop dup push sin * 
over sin pop cos * + push
sin * pop / pop > ;
: star1 0.12 pi 32 / 24 0.5 0.5 b ;
: circle x 0.5 - dup * y 0.5 - dup * + sqrt dup push 0.12 < pop 0.15 >  or ;
circle star1 not and
y 0.33 > over and
y 0.66 < rot and
y 0.33 > y 0.66 < and
