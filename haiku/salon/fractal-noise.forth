: f atan2 556677 * 1 mod ;
: k pop dup push ;
: a k / 1 mod ;
: b a negate 1 + ;
: cx x x k mod - ;
: cy y y k mod - ;
: dx cx k + ;
: dy cy k + ;
: sx .11 ;
: sy .6 ;
: q1 sx cx + sy cy + f x b * ;
: q2 sx dx + sy cy + f x a * ;
: q3 sx cx + sy dy + f x b * ;
: q4 sx dx + sy dy + f x a * ;
: l q1 q2 + y b *
    q3 q4 + y a * + ;
: i
  pop .5 * push
  .66 * dup -rot l * + swap ;
1 push 0 .6 i i i i i i i
drop pop drop
dup dup
