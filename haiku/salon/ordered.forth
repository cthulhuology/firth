: cell 64 * 1 mod ;
: col0 y cell dup .5 < if
  .25 < if 1 else 25 then else
  .75 < if 7 else 31 then then ;
: col1 y cell dup .5 < if
  .25 < if 17 else 9 then else
  .75 < if 23 else 15 then then ;
: col2 y cell dup .5 < if
  .25 < if 5 else 29 then else
  .75 < if 3 else 27 then then ;
: col3 y cell dup .5 < if
  .25 < if 21 else 13 then else
  .75 < if 19 else 11 then then ;

x cell dup .5 < if
  .25 < if col0 else col1 then else
  .75 < if col2 else col3 then then
32 / x y bwsample < dup dup
