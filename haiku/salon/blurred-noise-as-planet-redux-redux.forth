: k 1 32 / ;
: s 1 + swap 1 + ;
: f s atan2 596677 * 1 mod ;
: c dup k mod - ;
: d c k + ;
: a k / 1 mod ;
: b a negate 1 + ;
: sd swap dup ;
: q1 c sd b swap c rot f * ;
: q2 c sd a swap d rot f * ;
: q3 d sd b swap c rot f * ;
: q4 d sd a swap d rot f * ;
: q12 2dup q1 -rot q2 + ;
: q34 2dup q3 -rot q4 + ;
: l 2dup dup b -rot q12 *
  -rot dup a -rot q34 * + ;
x y l dup push dup 0.75 t cos * > * pop dup push dup 0.45 t cos * > * pop 0.45 t cos * < 
