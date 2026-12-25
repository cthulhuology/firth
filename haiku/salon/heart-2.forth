: xo .5 ; : yo .7 ;
: h - y yo - atan2 pi 2 * / .5 +
  yo y - 2 ** xo x - 2 ** + sqrt
  + .5 < ;
: heart x xo h xo x h + ; heart
