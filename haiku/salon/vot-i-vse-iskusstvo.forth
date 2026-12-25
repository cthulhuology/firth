: dx x 0.5 - ;
: dy y 0.5 - ;
: r 0.4 ;
: h r 0.5 * ;
: w 0.03 ;
: svastika dx abs w < dy abs h < and dy 0 < if dx h < dx 0 > and else dx 0 < dx 0 h - > and then dy abs h - w + abs w < and or
dy abs w < dx abs h < and dx 0 > if dy h < dy 0 > and else dy 0 < dy 0 h - > and then dx abs h - w + abs w < and or or ;
: circle dx dx * dy dy * + sqrt r < ;
svastika not
svastika not circle and
svastika not circle and
