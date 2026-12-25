: 2drop drop drop ;
: px 4 * dup 1 mod - ;
: chess >r px r> px + 2 mod 1 < ;
: bound >r dup * r> dup * + 1 < ;
: map >r r@ dup * negate 1 + sqrt / r> ;
: spin >r t - 1 mod r> ;
: map-chess 2dup bound if map spin chess else 2drop 0 then ;
: center >r 2 * 1 - r> 2 * 1 - ;
x y center map-chess dup dup
