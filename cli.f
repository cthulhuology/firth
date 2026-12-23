\ cli.f
\
\ Interactive REPL accept, for testing the core system from stdin.
\
\ cli-accept reads one line into the temporary buffer 'TIB a character at a time
\ until a newline, sets #TIB to the length and >IN to 0, then returns the length.
\ refill then hands 'TIB to the main eval loop, which runs the line -- the net
\ effect is executing the line as   [ ...code from 'TIB... ]  .
\
\ cli-init is the hook: it points 'TIB at the line buffer and revectors >ACCEPT
\ to cli-accept, replacing the source-slurping accept once the system is up.
\
\ Firth words used: sys_read, (syscall.f), @d / !d (core.f, r13-relative fetch/
\ store), c@ / c! / 0= / 1+ / <> / and / dup / over / drop (alu.f), begin/while/
\ repeat / if/then (asm.f), create / variable / ['] (core.f).

create tibbuf |TIB| allot	\ temporary line buffer; 'TIB is pointed here
variable ch			\ one-byte read scratch cell

\ key ( -- c ) : read one byte from stdin (fd 0); -1 at end of input
: key ( -- c )
    0 ch 1 sys_read, 0= if -1 else ch c@ then ;

\ cli-accept ( -- n ) : read one line into 'TIB (newline not stored); set #TIB to
\ the length and >IN to 0; return the length.  stops at newline, EOF, or when the
\ buffer is full (count = |TIB|), so we never write past the |TIB|-byte tibbuf.
\ a 0 result (empty line or EOF) tells refill to fall back to quit.
: cli-accept ( -- n )
    0					\ count
    begin
	key				\ ( count c )
	dup 10 <>  over -1 <>  and >r	\ R: c is a real char (not newline / EOF)
	over |TIB| <  r> and		\ keep = count < |TIB|  AND  c is a real char
    while				\ ( count c )
	over 'TIB @d + c!		\ 'TIB[count] = c   (count < |TIB|, in bounds)
	1+				\ count++
    repeat
    drop				\ ( count )
    dup #TIB !d				\ #TIB = count
    0 >IN !d ;				\ >IN  = 0  (return count)

\ cli-init ( -- ) : enter interactive mode -- aim 'TIB at the line buffer and
\ revector >ACCEPT to cli-accept.  the quit/eval loop then reads and runs one
\ line at a time, each as [ ...code... ].
: cli-init ( -- )
    tibbuf 'TIB !d
    ['] cli-accept >ACCEPT !d ;
