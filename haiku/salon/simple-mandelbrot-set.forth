: fx x 0.8 - 2.5 * ;
: fy y 0.5 - 2.5 * ;
: l2 ( zr zi -- normsq ) dup * swap dup * + ;
: mi ( zr zi -- zr' zi' )
  over over ( zr zi zr zi )
  dup * negate swap dup * + fx + ( zr zi zr' )
  rot rot ( zr' zr zi )
  * 2 * fy + ( zr' zi' )
  ;
: mi4 mi mi mi mi ;
: mi16 mi4 mi4 mi4 mi4 ;
: mandel 0.0 0.0 mi16 2dup
  l2 2.0 < if
    mi16 l2 2.0 < if 0.0 else 1.0 then
  else
    drop drop 0.125
  then ;
mandel
