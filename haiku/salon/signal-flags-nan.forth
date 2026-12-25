: xor 2dup or -rot and not and ;
: ybars x 2 * 1 mod .5 < ;
: xbars y 2 * 1 mod .5 > ;
: check xbars ybars xor ;
check check 1
