: z mod pi * 30 / 
dup sin swap cos ;

: circle ( r cx cy -- bool )
2.5 / 0.5 + y - 2.5 ** swap
2.5 / 0.5 + x - 2.5 ** +
sqrt > ;

0.04 t 60 z circle
0.03 t 60 / 60 z circle
0.02 t 3600 / 12 mod pi * 6 / dup sin swap cos circle
