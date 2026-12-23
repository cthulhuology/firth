\ Native command-line and stream input. Input stays in SOURCE so names and
\ string literals remain valid after subsequent input lines are read.

create io-byte 8 allot
create tty-settings 64 allot
0 value input-fd
0 value eval-input
0 value argv-index
0 value input-eof
0 value input-length
0 value prompt?

: diagnostic ( a n -- ) 2 -rot sys_write, drop ;
: cli-fail ( a n -- )
    diagnostic 10 io-byte c! io-byte 1 diagnostic 1 sys_exit, ;
: bye 0 sys_exit, ;
: type ( a n -- )
    begin dup 0 > while
        2dup 1 -rot sys_write, dup -4 = if drop else
            dup 0 <= if s" output failed" cli-fail then /string
        then
    repeat 2drop ;
: emit ( c -- ) io-byte c! io-byte 1 type ;
: cr 10 emit ;
: space 32 emit ;
\ Keep digits negative to handle the most negative signed cell as well.
: .digits ( negative-n -- )
    dup 10 / dup if .digits else drop then
    dup 10 / 10 * - negate 48 + emit ;
: . ( n -- ) dup 0 < if 45 emit else negate then .digits space ;
: words
    >LAST @d begin dup @ while
        dup 16 + @ source-origin + over 8 + @ type space 24 -
    repeat drop cr ;
: zcount ( z -- a n ) dup begin dup c@ while 1+ repeat over - ;
: argument ( n -- z ) cells ARGV @d + @ ;

: key ( -- c )
    argv-index if
        eval-input c@ dup if eval-input 1+ to eval-input else
            drop argv-index 1+ to argv-index
            argv-index ARGC @d < if
                argv-index argument to eval-input 32
            else 0 to argv-index 10 then
        then exit
    then
    begin
        input-fd io-byte 1 sys_read,
        dup 1 = if drop io-byte c@ exit then
        dup 0= if drop -1 exit then
        -4 <> if s" input failed" cli-fail then
    again ;
: input-finished
    COLON-OPEN @d if s" unfinished definition at end of input" cli-fail then
    input-fd if
        input-fd sys_close, drop 0 to input-fd 0 to input-eof
        0 $5401 tty-settings sys_ioctl, 0= to prompt?
    else bye then ;
: cli-accept ( saved-tos -- n )
    \ refill has saved TOS already; its native reader replaces that duplicate.
    drop
    begin
        input-eof if input-finished then
        prompt? argv-index 0= and if s" firth> " type then
        source-origin >SOURCE @d + 'TIB !d 0 to input-length
        begin key dup 10 <> over -1 <> and while
            input-length |TIB| >= if s" input line exceeds 256 bytes" cli-fail then
            >SOURCE @d input-length + 1+ #SOURCE @d >= if s" source storage full" cli-fail then
            'TIB @d input-length + c! input-length 1+ to input-length
        repeat
        -1 = to input-eof
        input-length if
            10 'TIB @d input-length + c!
            >SOURCE @d input-length + 1+ >SOURCE !d
            input-length #TIB !d
            0 >IN !d 0 IN> !d 0 #IN !d
            input-length exit
        then
    again ;

: cli-unknown
    s" unknown word: " diagnostic
    'TIB @d IN> @d + #IN @d diagnostic
    s" " cli-fail ;

def cli-error
    rax rax test, offset6 error #jle,
    offset cli-unknown #jmp,

def cli-enter
    offset quit #jmp,

: cli-init
    ['] cli-accept >ACCEPT !d ['] cli-error >ERROR !d ;
create pathbuf |TIB| 1+ allot
: >path ( a n -- z )
    dup |TIB| > if s" path exceeds 256 bytes" cli-fail then
    dup pathbuf + 0 swap c!
    0 do dup i + c@ pathbuf i + c! loop drop pathbuf ;
: run ( a n -- )
    >path 0 0 sys_open, dup 0 < if s" cannot open input file" cli-fail then
    to input-fd 0 to argv-index 0 to input-eof 0 to prompt? ;
: rebuild ( a n -- ) >path BUILD-OUTPUT !d rebuild-code ;
: selftest self-check ;
: help
    s" Usage: firth [Firth source ...]
No arguments: read stdin; interactive terminals get a prompt.
After CLI source, continue reading stdin. Add bye to exit immediately.
Examples:
  firth 20 22 + . cr
  firth words
  firth 's" type 34 emit s"  demo.f" type 34 emit s"  run'
  firth 's" type 34 emit s"  firth.next" type 34 emit s"  rebuild'
Use bye to exit. selftest checks the compiler.
" type ;
: main
    0 $5401 tty-settings sys_ioctl, 0= to prompt?
    ARGC @d 1 > if 1 to argv-index 1 argument to eval-input then
    cli-init cli-enter ;
