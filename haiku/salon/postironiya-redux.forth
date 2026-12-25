: k t 2 / sin abs ;
: dx x 0.5 - t 7 * sin * y  0.5 - t 7 * cos * - ;
: dy x 0.5 - t 7 * cos * y  0.5 - t 7 * sin * + ;
: r 0.4 k * ;
: h r 0.5 * k * ;
: w 0.03 k * ;
: svastika dx abs w < dy abs h < and dy 0 < if dx h < dx 0 > and else dx 0 < dx 0 h - > and then dy abs h - w + abs w < and or
dy abs w < dx abs h < and dx 0 > if dy h < dy 0 > and else dy 0 < dy 0 h - > and then dx abs h - w + abs w < and or or ;
: circle dx dx * dy dy * + sqrt r < ;
svastika not
svastika not circle and
svastika not circle and
