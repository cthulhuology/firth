: n 21 ;
: x x .5 - ; : y y .5 - ;
: r x x * y y * + sqrt ;
: f n 2 / floor ;
: q sin f * n 2 / ceil + ;
: th x y atan2 t q * ;
: tr th cos th 3 * cos 9 / - th 5 * cos 25 / + ;
: st 0.2 tr 15 / + r > ;
: b * sin 2 / .5 + * ;
: c r 3 * ;
: r st t 3 b ;
: g st t 5 b ;
: b st t 7 b ;
r g b c
