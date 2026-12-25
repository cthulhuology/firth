: b \ r0 alpha n x0 y0 -- flag 
  y - swap x - 2dup dup *
  swap dup * + sqrt push \ sqrt((x0-x)**2+(y0-y)**2)
  swap atan2 \ theta
  over pi swap / 2 * mod pi rot / - abs push \ beta 
  dup cos pop dup push sin * 
  over sin pop cos * + push
  sin * pop / pop > ;
1 
0.12 pi 10 / 5 0.2 0.75 b
0.03 pi 10 / 5 0.35 0.9 b or
0.03 pi 10 / 5 0.4 0.8 b or
0.03 pi 10 / 5 0.4 0.7 b or
0.03 pi 10 / 5 0.35 0.6 b or
0
