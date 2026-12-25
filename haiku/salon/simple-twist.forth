( options )
: side_length .25 ;         ( side length of the twist )
: y_time_dialation pi y * ; ( controls amount of twist )
: y_speed .25 ;             ( speed that it moves down in Hz )

( primitives )
: time 2 pi * t * y_speed * y_time_dialation + ;
: edge ( t0 -- x_position )         time + sin side_length 2 / * .5 + ;
: corner ( t0 -- 1or0 )             dup edge .01 + x >= swap edge x < * ;
: surface_mask ( t0a t0b -- 1or0 )  edge x > swap edge x <= * ;
: surface_color ( t0a t0b -- 0to1 ) edge swap edge - side_length / ;
: surface ( t0a t0b -- 1or0 )       2dup surface_mask -rot surface_color * ; ( should calculate edges here instead of in mask and color. oh well )

( corner start times )
: a 0 ;
: b pi 2 / ;
: c pi ;
: d pi 2 / 3 * ;

( effects. you'd want to calculate d up front and then add it as you calculate the others for more efficiency )
: corners 
  a corner d corner +
  b corner d corner +
  c corner d corner +
;

: surfaces
  a b surface d a surface +
  b c surface d a surface +
  c d surface d a surface +
;

: both corners push surfaces push z+ pop pop + ;

both
