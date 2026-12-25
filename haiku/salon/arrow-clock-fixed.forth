: x(t) pi * 2 * dup push cos x .5 - * pop sin y .5 - * - .5 + ;
: y(t) pi * 2 * dup push sin x .5 - * pop cos y .5 - * + .5 + ;
: sec t 60 mod floor 60 / x(t) ;
: min t 60 / floor 60 mod 60 / x(t) ;
: hour t 3600 / floor 12 mod 12 / x(t) ;
: arrow dup .49 > swap .51 < and ;

sec arrow
min arrow
hour arrow
