: b \ r0 alpha n x0 y0 -- flag 
y - swap x - 2dup dup *
swap dup * + sqrt push \ sqrt((x0-x)**2+(y0-y)**2)
swap atan2 pi 16 / + \ theta
over pi swap / 2 * mod pi rot / - abs push \ beta 
dup cos pop dup push sin * 
over sin pop cos * + push
sin * pop / pop > ;
: star 0.25 pi 16 / 16 0.5 0.6 b
 y 0.6 > and ;
: red y  1 x 2 * - < y x 2 * 1 - < or ;
red y 0.4 < or star or
red not y 0.4 < and star or
red not y 0.6 < and
