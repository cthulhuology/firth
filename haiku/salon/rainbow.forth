: r x .5 - dup * y .0 - dup * + sqrt ;
: f r dup >r 20 * + sin -1 * r> dup 0.4 > swap .7 < and * ;
5 f 0 f 1 f
