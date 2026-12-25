: scale 3.14 ;
: zoom pi 1027 * ;
: offset scale 1 / ;
: xsize x scale * mx offset ;
: ysize y scale * my offset ;
: circle xsize + - dup * ysize + - dup * + sqrt  dup t zoom / * tan dup ;
circle + t circle * circle + sin t * sin + 1.75 * t 8 * sin +
