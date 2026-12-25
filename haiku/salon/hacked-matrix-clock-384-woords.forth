: s t floor 10 mod ;
: u t 60 / floor 60 mod ;
: h t 7890 / floor 60 mod ;

: ts 
           s  8 <=     280 s +               *
  8 s <=   m 22 <=  *  271 17 s 8 - * -      *  +
  23 s <=  s 37 <=  *  38 s -                *  +
  38 s <=  s 52 <=  *  s 37 - 17 *           *  +
  53 s <=              220 s +               *  +
;

: tm 
           m  7 <=     280 m +               *
  8 m <=   m 22 <=  *  271 17 m 8 - * -      *  +
  23 m <=  m 37 <=  *  38 m -                *  +
  38 m <=  m 52 <=  *  m 37 - 17 *           *  +
  53 m <=   random           220 m +               *  +
;

: th 
           h  7 <=     280 h +               *
  8 h <=   h 22 <=  *  271 17 h 8 - * -      *  +
  23 h <=  h 37 <=  *  38 h -                *  +
  38 h <=  h 52 <=  *  h 37 - 17 *           *  +
  53 h <=              220 h +               *  +
;

: ix x 17 * floor ;    
: iy y 17 * floor ;    
: i ix iy 17 * + ;

: f
i 17 mod 16 = 
i 17 mod 0 = or
i 16 < or
i 272 > or
ix 3 <> *
ix 8 <> *
ix 13 <> *
iy 3 <> *
iy 8 <> *
iy 13 <> *
ix 0 = iy 0 = * not *
ix 0 = iy 16 = * not *
ix 16 = iy 0 = * not *
ix 16 = iy 16 = * not *
0.15 *
;

: marker 
  i 275 = 
  i 280 = +
  i 285 = +
  i 237 = +
  i 152 = +
  i 67 = +
  i 13 = +
  i 8 = +
  i 3 = +
  i 51 = +
  i 136 = +
  i 221 = +
  0.25 * ;

ts i = marker + f +
tm i = marker + f +
th i = marker + f +
