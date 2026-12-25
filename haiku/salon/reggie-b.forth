: nip swap drop ;
: 3dup >r 2dup r@ -rot r> ;
: 3drop drop drop drop ;
: 3max max max ;
: 3min min min ;
: maxmin 3dup 3min >r 3max r> ;
: lum maxmin + 2 / ;
: sat
  3dup lum 0.5 <= if maxmin 2dup + >r - r> / else 
  maxmin 2dup + negate 2 + >r - r> / then ;
: reddish 3dup 3max nip nip = ;
: greenish 3dup 3max nip = nip ;
: bluish 3dup 3max = nip nip ;
x y sample 3dup bluish >r 3dup greenish >r reddish r> r>
