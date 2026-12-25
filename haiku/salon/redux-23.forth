: ts8 t sin 8 / ;
: ts6 t .6 * sin 8 / ;
: x x .5 - ts8 + ; : y y .47 - ts8 + ;
: a x y atan2
  over * .5 + floor swap / ;
: f 1 swap - ;
: q >r x y
  .6 a cos 1 a sin z* r> - 
  swap .6 / abs + abs f ;
.4 0 0
q 4 / .29 q
9 **
