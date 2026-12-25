
: t t sin ;
: x x .5 - ;
: y y .5 - ;

: r x x * y y * + sqrt ;

: tsin t sin ;
: tcos t cos ;

: x1 x tcos * y tsin * - ;
: y1 x tsin * y tcos * + ;

x1 100 * sin
y1 100 * sin
t r + 2 / 50 * sin
