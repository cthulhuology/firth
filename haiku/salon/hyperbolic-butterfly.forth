: x x .5 - ;
: y y .5 - ;

: u x y / sqrt log ;
: v x y * sqrt ;

: b t sin 1 + .5 * 99 * 1 + ;
: a t cos 1 + .5 * 99 * 1 + ;

u b * 5 mod 1 <
v a * 5 mod 1 <
