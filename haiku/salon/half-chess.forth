: 2drop drop drop ;
: px 8 * dup 1 mod - ;
: chess >r px r> px + 2 mod 1 < ;
: half negate 1 + < ;
: half-chess 2dup half if chess else 2drop 0 then ;
x y half-chess dup dup

