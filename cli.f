
\ Native command-line and stream input. Input stays in SOURCE so names and
\ string literals remain valid after subsequent input lines are read.
create io-byte 8 allot

\ Reserve storage for tty-settings.
create tty-settings 64 allot

\ Track the selected input file descriptor.
0 value input-fd

\ Track the current CLI argument byte pointer.
0 value eval-input

\ Track the next CLI argument.
0 value argv-index

\ Track end of the current input stream.
0 value input-eof

\ Track the current input line length.
0 value input-length

\ Track whether input comes from an interactive terminal.
0 value prompt?

\ Write a diagnostic to stderr.
: diagnostic ( a n -- ) 2 -rot sys_write, drop ;

\ Report an input or output failure and exit nonzero.
: cli-fail ( a n -- )
    diagnostic 10 io-byte c! io-byte 1 diagnostic 1 sys_exit, ;

\ Exit successfully.
: bye 0 sys_exit, ;

\ Write a byte string to stdout, handling short writes and interruptions.
: type ( a n -- )
    begin dup 0 > while
        2dup 1 -rot sys_write, dup -4 = if drop else
            dup 0 <= if s" output failed" cli-fail then /string
        then
    repeat 2drop ;

\ Write one character to stdout.
: emit ( c -- ) io-byte c! io-byte 1 type ;

\ Write a newline.
: cr 10 emit ;

\ Write one space.
: space 32 emit ;

\ Keep digits negative to handle the most negative signed cell as well.
: .digits ( negative-n -- )
    dup 10 / dup if .digits else drop then
    dup 10 / 10 * - negate 48 + emit ;

\ Print a signed decimal cell followed by a space.
: . ( n -- ) dup 0 < if 45 emit else negate then .digits space ;

\ List dictionary names from newest to oldest.
: words
    >LAST @d begin dup @ while
        dup 16 + @ source-origin + over 8 + @ type space 24 -
    repeat drop cr ;

\ Measure a NUL-terminated string.
: zcount ( z -- a n ) dup begin dup c@ while 1+ repeat over - ;

\ Return a process argument by index.
: argument ( n -- z ) cells ARGV @d + @ ;

\ Read one byte from CLI arguments or the selected input stream.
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

\ Resume stdin after a file, or exit at stdin EOF.
: input-finished
    input-fd if
        input-fd sys_close, drop 0 to input-fd 0 to input-eof
        0 $5401 tty-settings sys_ioctl, 0= to prompt?
    else bye then ;

\ Read a line, retaining its newline so the parser sees blank lines.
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
        input-length input-eof 0= or if
            >SOURCE @d input-length + #SOURCE @d >= if s" source storage full" cli-fail then
            10 'TIB @d input-length + c!
            >SOURCE @d input-length + 1+ >SOURCE !d
            input-length 1+ #TIB !d
            0 >IN !d 0 IN> !d 0 #IN !d
            input-length 1+ exit
        then
    again ;

\ Report the unknown input token.
: cli-unknown
    s" unknown word: " diagnostic
    'TIB @d IN> @d + #IN @d diagnostic
    s" " cli-fail ;

\ Handle normal dispatch or transfer to the CLI diagnostic.
def cli-error
    rax rax test, offset6 error #jle,
    offset cli-unknown #jmp,

\ Enter the native input loop.
def cli-enter
    offset quit #jmp,

\ Install the CLI reader and error hook.
: cli-init
    ['] cli-accept >ACCEPT !d ['] cli-error >ERROR !d ;

\ Reserve storage for pathbuf.
create pathbuf |TIB| 1+ allot

\ Copy a byte string to a bounded NUL-terminated path buffer.
: >path ( a n -- z )
    dup |TIB| > if s" path exceeds 256 bytes" cli-fail then
    dup pathbuf + 0 swap c!
    0 do dup i + c@ pathbuf i + c! loop drop pathbuf ;

\ Open a counted library path with RTLD_NOW; return zero on loader failure.
: open-library ( a n -- handle ) >path 2 dlopen ;

\ Resolve a counted symbol name; use dlerror to distinguish lookup failures.
: find-symbol ( handle a n -- address ) >path dlsym ;

\ Select a file as the next input stream.
: run ( a n -- )
    >path 0 0 sys_open, dup 0 < if s" cannot open input file" cli-fail then
    to input-fd 0 to argv-index 0 to input-eof 0 to prompt? ;

\ Recompile embedded sources into the requested executable.
: rebuild ( a n -- ) >path BUILD-OUTPUT !d rebuild-code ;

\ Run the native compiler self-check.
: selftest self-check ;

\ Print CLI usage and examples.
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

\ Evaluate CLI source and continue reading stdin.
: main
    0 $5401 tty-settings sys_ioctl, 0= to prompt?
    ARGC @d 1 > if 1 to argv-index 1 argument to eval-input then
    cli-init cli-enter ;
