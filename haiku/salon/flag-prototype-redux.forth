: ox x ;
: oy y ;
: x x 1.1 * ;
: y y 1.5 * 0.25 - ;
: x x t + .7 * sin y x min 1.3 * t + 1.1 * sin * dup * 10 / x + ;
: y y t + 1.1 * sin x .7 * sin * dup * y + ;
: clip x 0 > x 1 < * y 0 > * y 1 < * * ;
: iclip 1 1 clip - * ;
: sun ox 0.5 + oy * 4 pow ;

x clip 
1 oy ox 0.4 * + - sun + iclip +

y clip 
1 oy ox 0.3 * + - sun + iclip +

x y * 10 * 1 mod clip
1 oy ox 0.2 * + - y + sun - iclip +
