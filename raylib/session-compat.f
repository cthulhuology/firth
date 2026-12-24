\ Compile compat.f and cstruct.f, then exercise locals, strings, loops, and structs.
\ run does not nest. Feed this file on stdin from the repository root:
\   ./firth < raylib/session-compat.f

s" raylib/compat.f" run

s" raylib/cstruct.f" run

\ Fail the session when two cells differ.

: expect ( expected got -- )
    2dup <> if
        swap
        s" expected " type . s" got " type . cr
        s" compat failed" cli-fail
    then
    2drop ;

\ Rightmost local is the top cell.

: add3
    locals| a b c |
    a b + c + ;

1 2 3 add3 6 expect

\ A zero-length z" still has a terminator. The length word sees the text only.

: hi-len
    z" hi" zcount nip ;

hi-len 2 expect

\ Pictured output keeps the sign in front of the digits.

: neg42
    -42 dup abs s>d <# #s rot sign #> ;

neg42 s" -42" compare 0 expect

\ leave must skip the loop epilogue exactly once.

: sumleave
    0 10 0 do
        i 5 = if leave then
        i +
    loop ;

sumleave 10 expect

\ Packed fields. The size word is patched when ;struct runs.

struct /Pair
    c_int pair.a
    c_int pair.b
;struct

/Pair 8 expect

create pairbuf /Pair allot

42 pairbuf pair.b l!

pairbuf pair.b l@ 42 expect

/Pair extends /Pair3
    c_int pair.c
;struct

/Pair3 12 expect

0e fcos fround f>s 1 expect

z" true" system 0 expect

s" compat ok" type cr

bye
