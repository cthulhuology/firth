\ Firth stand-ins for the SwiftForth words used by the raylib sources.
\ Scratch compilation stays in force: no blank lines inside a colon body.

\ Call an execution token and return here. execute tail-jumps, which would
\ skip the rest of a defining word such as value or create.

def call-xt ( xt -- )
    rdx rax mov,
    rdx rdx test,
    3 #jns,
    rdx neg,
    rdx rbx add,
    rax -8 [rbp] mov,
    rbp -8 #add,
    rdx call,
    ret,

\ Copy a data-stack cell. 0 pick is dup.

def pick ( n -- x )
    rax 1 #add,
    rax 3 #shl,
    rax neg,
    rax rbp add,
    rax 0 [rax] mov,
    ret,

\ Sign-extend a 32-bit cell. Raylib int fields are four bytes.

def l@ ( a -- n )
    rax 0 [rax] movsxd,
    ret,

\ Zero-extend a 16-bit cell.

def w@ ( a -- n )
    rax 0 [rax] movzxw,
    ret,

\ Exchange two cell pairs.

: 2swap ( a b c d -- c d a b )
    >r rot rot r> -rot ;

\ Copy the second pair to the top.

: 2over ( a b c d -- a b c d a b )
    >r >r 2dup r> r> 2swap ;

\ Drop three cells.

: 3drop ( a b c -- )
    2drop drop ;

\ Double a cell.

: 2* ( n -- n*2 )
    dup + ;

\ Halve a cell with an arithmetic shift.

def 2/ ( n -- n/2 )
    rax 1 #sar,
    ret,

\ True when the cell is not zero.

: 0<> ( n -- flag )
    0= invert ;

\ Store the low 16 bits, little-endian.

: w! ( n a -- )
    2dup c!
    1+ swap 8 rshift swap c! ;

\ Sign-extend a 32-bit field. l@ already does this.

: l@s ( a -- n )
    l@ ;

\ True when the top cell is negative.

: 0< ( n -- flag )
    0 < ;

\ True when the top cell is positive.

: 0> ( n -- flag )
    0 > ;

\ Blank character.

32 constant bl

\ Address unit of one cell.

8 constant cell

\ Advance by one address unit. Byte-addressed, so this is a no-op.

: chars ( n -- n ) ;

\ Compile or interpret the following character as a literal.

: char ( "c" -- )
    ['] [char] call-xt ; immediate

\ Transient scratch used by place and pictured output.

create pad 256 allot

\ Append one byte to the data space.

: c, ( c -- )
    here c! 1 allot ;

\ Store a single-precision value and advance the data frontier.

: sf, ( F: r -- )
    here sf! 4 allot ;

\ Byte size of a C float. Vector helpers use it as a stride.

4 constant |sf|

\ Divide, leaving the remainder under the quotient.

: /mod ( a b -- rem quot )
    2dup / >r r@ * - r> ;

\ Remainder of division.

: mod ( a b -- rem )
    /mod drop ;

\ Absolute value.

: abs ( n -- u )
    dup 0< if negate then ;

\ Sign-extend a cell to a double. The high cell is 0 or -1.

: s>d ( n -- lo hi )
    dup 0< ;

\ Copy n bytes. A zero count copies nothing.

: move ( src dest n -- )
    dup 0= if drop 2drop exit then
    0 do
        over i + c@ over i + c!
    loop
    2drop ;

\ Store c through n bytes. A zero count stores nothing.

: fill ( a n c -- )
    \ Keep the byte below the loop frame on the data stack.
    swap
    dup 0= if drop 2drop exit then
    0 do
        dup 2 pick i + c!
    loop
    2drop ;

\ Address range as the limit under the start.

: bounds ( a n -- a+n a )
    over + swap ;

\ Counted string to address and length.

: count ( a -- a+1 n )
    dup 1+ swap c@ ;

\ Store a counted string at dest.

: place ( a n dest -- )
    2dup c! 1+ swap move ;

\ Emit n spaces. A non-positive count emits nothing.

: spaces ( n -- )
    dup 0> 0= if drop exit then
    0 do space loop ;

\ Pictured numeric output. The hold area grows downward.

create holdbuf 128 allot

\ Next free byte in the hold area. <# resets it to the end.

variable holdp

\ Insert one character in front of the pictured text.

: hold ( c -- )
    holdp @ 1- dup holdp ! c! ;

\ Begin a pictured conversion. lo and hi stay on the stack.

: <# ( lo hi -- lo hi )
    holdbuf 128 + holdp ! ;

\ Convert one digit from the unsigned low cell.

: # ( lo hi -- lo' hi' )
    swap 10 /mod -rot 48 + hold ;

\ Convert the remaining digits, including a zero.

: #s ( lo hi -- lo' hi' )
    begin # 2dup or 0= until ;

\ Hold a minus sign when n is negative.

: sign ( n -- )
    0< if 45 hold then ;

\ Finish a pictured conversion and return the text.

: #> ( lo hi -- a n )
    2drop holdp @ holdbuf 128 + over - ;

\ Scan state for z". The text is always copied so a NUL can be appended.

0 value z-off

\ Bytes copied for the current z" text.

0 value z-len

\ Compile a NUL-terminated string address. The delimiter space is required.
\ Reserve the bytes before writing them. A source rebuild zeroes allot.

: z" ( "ccc<quote>" -- )
    >IN @d 1+ to z-off
    0 to z-len
    begin
        z-off z-len + #TIB @d >= if
            s" unterminated z-string" cli-fail
        then
        'TIB @d z-off + z-len + c@ [char] " = if
            z-len 1+ allot
            here z-len 1+ -
            dup 'TIB @d z-off + swap z-len move
            dup z-len + 0 swap c!
            lit-address,
            z-off z-len + 1+ >IN !d
            exit
        then
        z-len 1+ to z-len
    again ; immediate

\ Look up a source name. Missing names return 0 rather than executing it.

: name>xt ( a n -- xt )
    >r
    >LAST @d
    begin
        dup @
    while
        dup 8 + @ r@ = if
            dup 16 + @ source-origin + over 8 + @
            3 pick r@ compare 0= if
                r> drop @ exit
            then
        then
        24 -
    repeat
    drop r> drop 0 ;

\ Execution token relative to the image being compiled.
\ A rebuild's dictionary tokens still name the parent copy.

: image-xt ( a n -- xt )
    name>xt
    dup 0= if exit then
    BUILD-CODE @d 0= if exit then
    dup 0< if build-offset + else build-offset - then ;

\ Captured before do, loop, and +loop are extended with leave.

: (do-xt) ( -- xt )
    ['] do ;

\ Original counted-loop closer.

: (loop-xt) ( -- xt )
    ['] loop ;

\ Original stepped-loop closer.

: (+loop-xt) ( -- xt )
    ['] +loop ;

\ Forward jumps planted by leave, resolved by the matching loop.

create leave-refs 64 cells allot

\ Saved leave-chain length for each nested do.

create leave-base 16 cells allot

\ Number of unresolved leave jumps.

0 value leave-n

\ Current do nesting depth.

0 value leave-level

\ Resolve the leave jumps planted inside the loop that just closed.

: resolve-leaves ( -- )
    leave-level 1- to leave-level
    leave-base leave-level cells + @
    begin
        dup leave-n <
    while
        dup leave-refs swap cells + @ resolve
        0 over cells leave-refs + !
        1+
    repeat
    drop
    leave-base leave-level cells + @ to leave-n ;

\ Remember this loop's leave chain. do and ?do share it.

: (do-leave) ( -- )
    leave-level 16 < 0= if s" do nested too deeply" cli-fail then
    leave-n leave-base leave-level cells + !
    leave-level 1+ to leave-level ;

\ Counted loop. The extra zero tells loop there is no empty-range skip.

: do ( -- 0 ref )
    (do-leave)
    (do-xt) call-xt
    0 swap ; immediate

\ Counted loop that does not enter when the index equals the limit.

: ?do ( -- skip ref )
    (do-leave)
    ['] 2dup call-xt
    ['] = call-xt
    ['] if call-xt
    ['] 2drop call-xt
    patch
    swap
    ['] then call-xt
    (do-xt) call-xt ; immediate

\ Close a counted loop, patch a ?do skip, and patch its leave jumps.

: loop ( skip ref -- )
    swap >r
    (loop-xt) call-xt
    r> ?dup if resolve then
    resolve-leaves ; immediate

\ Close a stepped loop, patch a ?do skip, and patch its leave jumps.

: +loop ( skip ref -- )
    swap >r
    (+loop-xt) call-xt
    r> ?dup if resolve then
    resolve-leaves ; immediate

\ Third counted-loop index. i is innermost and j is the next one out.

: k ( -- n )
    0 [rbp] rax mov, rbp 8 #add, rax 32 [rsp] mov, ; immediate

\ Discard the loop indices and jump past the matching loop.

: leave ( -- )
    ['] unloop call-xt
    leave-n 64 < 0= if s" too many leaves" cli-fail then
    patch
    leave-refs leave-n cells + !
    leave-n 1+ to leave-n ; immediate

\ Saved input while value parses a local name out of the source image.

0 value sav-tib

\ Saved >IN.

0 value sav-in

\ Saved #TIB.

0 value sav-ntib

\ Saved #IN.

0 value sav-nin

\ Saved IN>.

0 value sav-into

\ Dictionary entries of the locals currently being compiled.
\ Hidden again when the definition ends. The getter token lives in the entry.

create local-ents 16 cells allot

\ How many locals the current locals| has created.

0 value local-n

\ Address of the jump that skips the local value stubs.

0 value local-hole

\ Define one local value whose name already lives in the source image.
\ value is global, so locals are not re-entrant. That matches the examples.

: (make-local) ( a n -- xt )
    'TIB @d to sav-tib
    >IN @d to sav-in
    #TIB @d to sav-ntib
    #IN @d to sav-nin
    IN> @d to sav-into
    over 'TIB !d
    nip #TIB !d
    0 >IN !d
    'c
    0 ['] value call-xt
    scratch>
    19 +
    nip
    sav-into IN> !d
    sav-nin #IN !d
    sav-ntib #TIB !d
    sav-in >IN !d
    sav-tib 'TIB !d ;

\ Emit a call to a value's setter. The setter begins ten bytes after the getter.

: compile-setter ( xt -- )
    code-origin + 10 +
    $e8 ,c
    'c 'code +
    0 ,c 0 ,c 0 ,c 0 ,c
    swap over 4 + -
    swap l! ;

\ Compile local values and the stores that fill them from the data stack.
\ The rightmost name receives the top cell. The closing bar ends the list.

: locals| ( "name ... |" -- )
    $e9 ,c
    'c 'code + to local-hole
    0 ,c 0 ,c 0 ,c 0 ,c
    0 to local-n
    begin
        token dup 0= if s" unclosed locals" cli-fail then
        2dup 1 = swap c@ [char] | = and if
            2drop -1
        else
            local-n 16 < 0= if s" too many locals" cli-fail then
            (make-local)
            >LAST @d local-ents local-n cells + !
            local-n 1+ to local-n
            0
        then
    until
    'c 'code + local-hole 4 + - local-hole l!
    local-n
    begin
        dup 0>
    while
        1-
        dup local-ents swap cells + @ @
        compile-setter
    repeat
    drop
    0 to local-hole ; immediate

\ Drop local names so they do not hide words such as type.

: hide-locals ( -- )
    local-n 0= if exit then
    local-n
    begin
        1-
        dup local-ents swap cells + @
        8 + 0 swap !
        dup local-ents swap cells + 0 swap !
        dup 0=
    until
    drop
    0 to local-n ;

\ Return, then hide any locals from later lookup.
\ The bracket plants this word's own return. A semicolon token would see itself.

: ;
    $c3 ,c
    hide-locals
    [ $c3 ,c ]

immediate

\ Load a double stored at an image-relative data offset.

def f@d ( off -- ) ( F: -- r )
    rdx r13 mov,
    rdx rax add,
    0 [rdx] fld-d,
    rax -8 [rbp] mov,
    rbp -8 #add,
    ret,

\ Store a double at an image-relative data offset.

def f!d ( off -- ) ( F: r -- )
    rdx r13 mov,
    rdx rax add,
    0 [rdx] fstp-d,
    rax -8 [rbp] mov,
    rbp -8 #add,
    ret,

\ Float value. The getter pushes it and to stores it, like an integer value.

: fvalue ( F: r "name" -- )
    scratch>
    falign
    >DATA @d
    dup f!d
    dup 8 + >DATA !d
    code-origin 'c + >r
    const,
    entry,
    r@ ['] f@d code-origin + ,stub
    r> ['] f!d code-origin + ,stub
    >scratch ; immediate

\ Select libm before any later library switches. function: captures it now.

library libm libm.dll libm.so.6

\ C double cosine.

function: cos ( %%d -- %%d )

\ C double sine.

function: sin ( %%d -- %%d )

\ C atan2(y, x). The deeper float is y and the top float is x.

function: atan2 ( %%d %%d -- %%d )

\ C pow(base, exp). The deeper float is the base.

function: pow ( %%d %%d -- %%d )

\ C fmin. The two floats are unordered.

function: fmin ( %%d %%d -- %%d )

\ C fmax. The two floats are unordered.

function: fmax ( %%d %%d -- %%d )

\ C exp. The word name is the symbol the loader resolves.

function: exp ( %%d -- %%d )

\ C natural log.

function: log ( %%d -- %%d )

\ Select libc for process helpers. Earlier libm wrappers keep their library.

library libc libc.dll libc.so.6

\ Run a shell command. The argument is a NUL-terminated string.

function: system ( a -- i )

\ POSIX time. A null pointer asks for the current time.

function: time ( a -- a )

\ Broken-down local time. The result points at a static struct tm.

function: localtime ( a -- a )

\ ANS time and date. Seconds are deepest and the year is on top.

: time&date ( -- sec min hour day month year )
    0 time pad !
    pad localtime >r
    r@ l@
    r@ 4 + l@
    r@ 8 + l@
    r@ 12 + l@
    r@ 16 + l@ 1+
    r> 20 + l@ 1900 + ;

\ Float-stack cosine.

: fcos ( F: r -- r )
    cos ;

\ Float-stack sine.

: fsin ( F: r -- r )
    sin ;

\ Float-stack arctangent of y/x.

: fatan2 ( F: y x -- rad )
    atan2 ;

\ Float-stack power.

: f** ( F: base exp -- r )
    pow ;

\ Float-stack exponential.

: fexp ( F: r -- e^r )
    exp ;

\ Float-stack natural logarithm.

: fln ( F: r -- ln )
    log ;

\ Halve a float.

: f2/ ( F: r -- r/2 )
    2e f/ ;

\ No vocabulary in this image. Examples invoke /raylib after loading.

: /raylib ( -- ) ;


