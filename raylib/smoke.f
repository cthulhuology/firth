\ Headless checks for the libraylib bindings.
\ Integer, float, and aggregate calls run without opening a window.

\ Fail the session when two cells differ.

: expect ( got want -- )
    2dup <> if
        s" expected " type . s" got " type . cr
        s" smoke failed" cli-fail
    then
    2drop ;

\ Packed struct sizes must match the SysV layouts the wrappers copy.

: smoke-sizes ( -- )
    /Vector3 12 expect
    /Rectangle 16 expect
    /Texture 20 expect
    /Image 24 expect
    /Camera3D 44 expect
    /Font 48 expect
    /Mesh 120 expect ;

\ Integer and pointer calls, including the sign-extended color result.

: smoke-ints ( -- )
    42 SetRandomSeed
    1 10 GetRandomValue dup 1 < over 10 > or if
        s" random out of range " type . cr
        s" smoke failed" cli-fail
    then
    drop
    z" /lib64/libc.so.6" FileExists 1 expect
    z" /no/such/firth-raylib" FileExists 0 expect
    255 0 0 255 RGBA ColorToInt $ffffffff and $ff0000ff expect ;

\ Fade scales the alpha byte. Half of 255 rounds either way.

: smoke-fade ( -- )
    255 0 0 255 RGBA 0.5e Fade 24 rshift $ff and
    dup 127 = over 128 = or if drop exit then
    s" fade alpha " type . cr
    s" smoke failed" cli-fail ;

\ Overlapping rectangles, their intersection, and a point test.

create smoke-a 16 allot

create smoke-b 16 allot

create smoke-c 16 allot

create smoke-p 8 allot

: smoke-hit ( -- )
    0e 0e 10e 10e smoke-a Rectangle!
    5e 5e 10e 10e smoke-b Rectangle!
    smoke-a smoke-b CheckCollisionRecs 1 expect
    30e 30e 4e 4e smoke-b Rectangle!
    smoke-a smoke-b CheckCollisionRecs 0 expect
    0e 0e 10e 10e smoke-a Rectangle!
    5e 5e 10e 10e smoke-b Rectangle!
    smoke-c smoke-a smoke-b GetCollisionRec drop
    smoke-c sf@ f>s 5 expect
    smoke-c 4 + sf@ f>s 5 expect
    smoke-c 8 + sf@ f>s 5 expect
    smoke-c 12 + sf@ f>s 5 expect
    7e 7e smoke-p Vector2!
    smoke-p smoke-a CheckCollisionPointRec 1 expect
    20e 20e smoke-p Vector2!
    smoke-p smoke-a CheckCollisionPointRec 0 expect ;

\ Run every headless check. WaitTime takes a double and returns nothing.

: smoke ( -- )
    smoke-sizes
    smoke-ints
    smoke-fade
    smoke-hit
    0e WaitTime
    s" smoke ok" type cr ;
