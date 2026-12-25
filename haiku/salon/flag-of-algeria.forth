: b \ r0 alpha n x0 y0 -- flag 
y - swap x - 2dup dup *
swap dup * + sqrt push \ sqrt((x0-x)**2+(y0-y)**2)
swap atan2 pi 2 / - \ theta
over pi swap / 2 * mod pi rot / - abs push \ beta 
dup cos pop dup push sin * 
over sin pop cos * + push
sin * pop / pop > ;
: star 0.1 pi 10 / 5 0.6 0.5 b
;
: moon x 0.5 - dup * y 0.5 - dup * + sqrt 0.2 < 
 x 0.55 - dup * y 0.5 - dup * + sqrt 0.16 > and ;
moon star or x 0.5 > or
moon star or not
x 0.5 > over and
