: x x mx - sin mx + ;
: y y my - sin my + ;

: x x 0.5 - abs ;
: y y x sin 0.2 * - ;
: square ( n -- n ) dup * ;
: d ( x y -- d ) y - square swap x - square + sqrt ;
: nd ( s x y -- d ) y - square swap x - rot * square + sqrt ;
: mask ( n -- n ) 0.2 0.4 d 0.2 <
                  0.2 0.6 d 0.2 < and * ;
x 77 * 3 + cos .2 *
y x cos * + 5 0.15 0.55 nd 0.1 < -
mask
x 88 * y * 3 + cos .2 *
y x cos * + 2 0.15 0.55 nd 0.11 < - mask
y sin 0.2 * mask
