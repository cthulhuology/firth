: 2drop drop drop ;
: px 8 * dup 1 mod - ;
: chess >r px r> px + 2 mod 1 < ;
: bound dup * negate 1 + sqrt < ;
: map >r r@ dup * negate 1 + sqrt / r> ;
: spin >r t - 1 mod r> ;
: map-chess 2dup bound if map spin chess else 2drop 0 then ;
x y map-chess dup dup
