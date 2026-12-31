
\ Reserve room for the parsed command, a subshell wrapper, and stderr redirection.
create ed-shell-command 1040 allot

\ Copy shell output in bounded chunks without borrowing the parser's buffers.
create ed-shell-output 4096 allot

\ Stream stdout and stderr into the normal text sink and retain the exit status.
: ed-shell-run ( -- status )
    {: | stream fd count :}
    s" ( " ed-shell-command swap move
    shell-cmd ed-shell-command 2 + shell-len move
    10 ed-shell-command shell-len 2 + + c!
    s" ) 2>&1" ed-shell-command shell-len 3 + + swap move
    0 ed-shell-command shell-len 9 + + c!
    ed-shell-command s" r" >path popen to stream
    stream 0= if s" cannot start shell command" type cr -1 exit then
    stream fileno to fd
    begin
        fd ed-shell-output 4096 sys_read, to count
        count 0> if ed-shell-output count type then
        count 0> count -4 = or 0=
    until
    stream pclose ;

\ Retain the terminal shell parser for commands outside the graphical editor.
s" $" image-xt constant ed-terminal-shell

\ Parse an editor shell command and capture its output in the transcript.
: $ ( "rest-of-line" -- status )
    ed-opened @ 0= if ed-terminal-shell execute exit then
    0 to shell-len
    begin
        >IN @d #TIB @d >= if
            0 shell-cmd shell-len + c! ed-shell-run exit
        then
        'TIB @d >IN @d + c@
        dup 10 = if
            drop >IN @d 1+ >IN !d
            0 shell-cmd shell-len + c! ed-shell-run exit
        then
        dup 9 = over 32 = or shell-len 0= and if
            drop >IN @d 1+ >IN !d
        else
            shell-len 1023 >= if drop s" shell command exceeds 1023 bytes" dev-error then
            shell-cmd shell-len + c!
            shell-len 1+ to shell-len >IN @d 1+ >IN !d
        then
    again ; immediate

