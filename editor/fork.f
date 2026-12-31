
\ Sixteen child records: PID, output descriptor, wait status, state, EOF, source, length, reaped.
create ed-jobs 1024 allot

\ Pipe descriptors used only while starting a child.
create ed-job-pipe 8 allot

\ Wait-status destination for wait4.
create ed-job-wait 8 allot

\ Bounded per-frame output transfer buffer.
create ed-job-output 4096 allot

\ True only inside a forked command, where bye must exit all foreign threads.
variable ed-fork-child

\ Flush native stdio and terminate all threads belonging to a child command.
: ed-fork-exit ( status -- ) 0 fflush drop sys_exit_group, ;

\ One-millisecond pause used while awaiting nested child completion.
create ed-job-delay 16 allot

\ Yield the processor while forwarding a nested command's asynchronous output.
: ed-job-pause ( -- )
    0 ed-job-delay ! 1000000 ed-job-delay 8 + ! ed-job-delay 0 sys_nanosleep, drop ;

\ Locate a child record by slot number.
: ed-job-slot ( slot -- record ) 64 * ed-jobs + ;

\ Start each search after the last allocated slot, retaining recent completed statuses.
variable ed-job-next

\ Find a free child slot without overwriting active children.
: ed-job-free ( -- record|0 )
    {: | index record :} 16 0 do
        ed-job-next @ i + 15 and to index index ed-job-slot to record
        record 24 + @ 1 <> if index 1+ 15 and ed-job-next ! record unloop exit then
    loop 0 ;

\ Find a running child by PID, or return zero.
: ed-job-find ( pid -- record )
    {: pid :} 16 0 do i ed-job-slot dup @ pid = over 24 + @ 1 = and if unloop exit then drop loop 0 ;

\ Describe a managed child without changing its current status.
: ed-job-description ( record -- )
    {: record :} s" [child " type record @ .
    record 24 + @ 1 = if s" running]" type else
        record 16 + @ 127 and if s" signal " type record 16 + @ 127 and . else
            s" exited " type record 16 + @ 8 rshift 255 and .
        then s" ]" type
    then cr ;

\ Signal a managed child process group without touching unrelated processes.
: job-stop ( pid -- )
    ed-job-find dup 0= s" no running child with that PID" ?err
    @ negate 15 sys_kill, drop ;

\ Drain one child's available output without blocking the editor.
: ed-job-drain ( record -- )
    {: record | count :} record 32 + @ if exit then
    16 0 do
        record 8 + @ ed-job-output 4096 sys_read, to count
        count 0> if
            ed-fork-child @ if ed-job-output count type else ed-job-output count ed-log+ then
        else
            count -4 <> if
                count -11 <> if record 8 + @ sys_close, drop 1 record 32 + ! then
                unloop exit
            then
        then
    loop ;

\ Reap completed children and append their exit status after their final output.
: ed-jobs-poll ( -- )
    {: | record result :} 16 0 do i ed-job-slot to record
        record 24 + @ 1 = if
            record ed-job-drain
            record 56 + @ 0= if
                record @ ed-job-wait 1 0 sys_wait, to result
                result record @ = if ed-job-wait l@ record 16 + ! 1 record 56 + ! then
            then
            record 56 + @ record 32 + @ and if
                2 record 24 + ! ed-opened @ ed-fork-child @ or if record ed-job-description then
            then
        then
    loop ;

\ Refresh and list retained child statuses in the transcript or terminal.
: jobs ( -- )
    ed-jobs-poll 16 0 do i ed-job-slot dup @ if ed-job-description else drop then loop ;

\ Stop and reap owned children before the editor releases its resources.
: ed-jobs-close ( -- )
    {: | record result :} 16 0 do i ed-job-slot to record
        record 24 + @ 1 = if
            record @ negate 9 sys_kill, drop
            record 56 + @ 0= if
                begin record @ ed-job-wait 0 0 sys_wait, to result result -4 <> until
                result record @ = if ed-job-wait l@ record 16 + ! then
            then
            record 32 + @ 0= if record 8 + @ sys_close, drop then
            1 record 32 + ! 1 record 56 + ! 2 record 24 + !
        then
    loop ;

\ Recognize raylib FFI caches from the validated five-literal lazy-binding prologue.
: ed-fork-raylib-cache ( entry -- cache|0 )
    {: entry | code path length cache :} entry @ >code to code
    code code-origin < code 126 + permanent-end > or if 0 exit then
    code @ $48e2894900458948 <> if 0 exit then
    5 0 do
        code 31 + i 18 * + dup @ $08c5834800458948 <> if drop 0 unloop exit then
        8 + dup c@ 72 <> swap 1+ c@ 184 <> or if 0 unloop exit then
    loop
    code 41 + @ to cache code 59 + @ to path code 77 + @ to length
    cache 8192 < cache 16 + >DATA @d > or if 0 exit then
    path 0< length 0< or path length + >SOURCE @d > or if 0 exit then
    source-origin path + length s" libraylib.so" compare if 0 exit then
    code 95 + @ entry 16 + @ <> code 113 + @ entry 8 + @ <> or if 0 exit then
    cache >dfa ;

\ Symbol information used to locate the currently installed raylib library.
create ed-fork-library-info 32 allot

\ NUL-terminated loader path for a private in-memory graphics library copy.
create ed-fork-library-path 256 allot

\ Request software presentation explicitly when diagnosing child window startup.
variable ed-fork-software

\ Apply an optional child-only software presentation override; preserve hardware by default.
: ed-fork-presentation ( -- )
    ed-fork-software @ 0= if exit then
    s" LIBGL_ALWAYS_SOFTWARE" dup >r ed-fork-library-path swap move
    0 ed-fork-library-path r> + c!
    ed-fork-library-path s" 1" >path 1 setenv
    if s" cannot select child window presentation" diagnostic 1 ed-fork-exit then ;

\ Open a separate raylib/GLFW instance while sharing the process's system drivers.
: ed-fork-graphics-library ( -- library )
    {: | library source destination count a n :}
    s" libraylib.so" open-library s" InitWindow" find-symbol ed-fork-library-info dladdr
    0= if s" cannot locate child graphics runtime" diagnostic 1 ed-fork-exit then
    ed-fork-library-info @ 0 0 sys_open, to source
    s" firth-child-raylib" >path 1 0 0 0 0 319 sys6 to destination
    source 0< destination 0< or if s" cannot copy child graphics runtime" diagnostic 1 ed-fork-exit then
    begin
        source ed-job-output 4096 sys_read, to count
        count -4 <> if
            count 0< if s" cannot read child graphics runtime" diagnostic 1 ed-fork-exit then
            count 0= if source sys_close, drop
                s" /proc/self/fd/" dup to n ed-fork-library-path swap move
                destination 0 <# #s #> to count to a a ed-fork-library-path n + count move
                0 ed-fork-library-path n count + + c!
                ed-fork-library-path 10 dlopen to library destination sys_close, drop library exit
            then
            0 to n begin n count < while
                destination ed-job-output n + count n - sys_write,
                dup -4 = if drop else dup 0 <= if s" cannot write child graphics runtime" diagnostic 1 ed-fork-exit then n + to n then
            repeat
        then
    again ;

\ Give graphical children fresh raylib/GLFW globals instead of the editor's window.
: ed-fork-graphics ( -- )
    {: | library entry cache :} ed-opened @ 0= if exit then
    ed-fork-presentation
    ed-fork-graphics-library to library
    library 0= if dlerror dup if zcount diagnostic cr else drop then 1 ed-fork-exit then
    >LAST @d to entry begin entry @ while
        entry ed-fork-raylib-cache to cache cache if
            library cache ! library entry 16 + @ source-origin + entry 8 + @ find-symbol
            dup 0= if drop s" cannot isolate child graphics binding" diagnostic 1 ed-fork-exit then
            cache 8 + !
        then entry 24 - to entry
    repeat ;

\ Wait for nested blocks while forwarding their output to the owning editor.
: ed-fork-finish ( -- )
    begin ed-jobs-poll 0 16 0 do i ed-job-slot 24 + @ 1 = or loop dup if ed-job-pause then 0= until
    0 ed-fork-exit ;

\ Exit a child at source EOF rather than resuming its inherited editor input.
: ed-fork-read ( saved-tos -- length )
    drop input-fd 0< if ed-fork-finish then
    source-origin >SOURCE @d + 'TIB !d 0 to input-length
    begin
        input-fd io-byte 1 sys_read,
        dup -4 = if drop else
            dup 0< if drop s" child source read failed" diagnostic 1 ed-fork-exit then
            0= if
                input-fd sys_close, drop -1 to input-fd
                input-length 0= if ed-fork-finish then 10 io-byte c!
            then
            input-length |TIB| >= if s" child source line exceeds 256 bytes" diagnostic 1 ed-fork-exit then
            >SOURCE @d input-length + 1+ #SOURCE @d >= if s" child source storage full" diagnostic 1 ed-fork-exit then
            io-byte c@ 'TIB @d input-length + c! input-length 1+ to input-length
            io-byte c@ 10 = if
                >SOURCE @d input-length + >SOURCE !d input-length #TIB !d
                0 >IN !d 0 IN> !d 0 #IN !d input-length exit
            then
        then
    again ;

\ Fail only the child on unknown source instead of resetting the parent's REPL.
: ed-fork-unknown ( -- )
    s" unknown word in child: " diagnostic 'TIB @d IN> @d + #IN @d diagnostic cr 1 ed-fork-exit ;

\ Preserve evaluator dispatch while making unknown tokens terminal for the child.
def ed-fork-error
    rax rax test, offset6 error #jle, offset ed-fork-unknown #jmp,

\ Report an uncaught block exception and terminate the entire child process.
: ed-fork-evaluate ( -- )
    ['] eval catch dup if
        -2 = if @errmsg diagnostic else s" exception in child command" diagnostic then cr 1 ed-fork-exit
    then drop ed-fork-finish ;

\ Detach inherited inspector state while keeping ordinary application data and stacks.
: ed-fork-detach ( a n -- )
    {: a n | record fd :} 0 to cli-reader 0 to cli-writer 0 to debug-filter 1 ed-fork-child !
    0 ed-fork-release ! 0 ed-fork-restore !
    0 ed-runtime-active ! ed-scheduler-off 0 ed-yield-pending ! 0 ed-watch-active ! 0 ed-watch-auto !
    unbreak-all 0 16 debug-cell ! traps-off 0 to debug-filter
    16 0 do i ed-job-slot to record
        record 24 + @ 1 = record 32 + @ 0= and if record 8 + @ sys_close, drop then
    loop ed-jobs 1024 erase 0 ed-job-next !
    ed-fork-graphics
    0 ed-opened ! 1 ed-fork-child ! 0 editor-frame !
    0 to cli-reader 0 to cli-writer -1 to input-fd 0 to argv-index 0 to input-eof 0 to prompt?
    s" /dev/null" >path 0 0 sys_open, to fd fd 0 >= if fd 0 sys_dup2, drop fd if fd sys_close, drop then then
    0 catch-sp-off !d
    a 'TIB !d n #TIB !d 0 >IN !d 0 IN> !d 0 #IN !d 0 #LINE !d 0 'LINE !d
    ['] ed-fork-read >ACCEPT !d ['] ed-fork-error >ERROR !d
    6 0 do 0 PENDING-HOOKS i cells + !d loop
    >scratch ed-fork-evaluate ;

\ Start one asynchronous live-image child and leave its PID on the parent's stack.
: ed-fork-start ( a n -- pid )
    {: a n | record pid owner :} ed-jobs-poll ed-job-free to record
    record 0= s" all sixteen child slots are busy" ?err
    ed-job-pipe 524288 0 0 0 0 293 sys6 0<> s" cannot create child output pipe" ?err
    ed-job-pipe l@ 4 2048 0 0 0 72 sys6 if
        ed-job-pipe l@ sys_close, drop ed-job-pipe 4 + l@ sys_close, drop
        s" cannot make child output nonblocking" errmsg! -2 throw
    then
    sys_getpid, to owner
    ed-fork-release @ ?dup if execute then
    0 fflush drop fork to pid pid 0< if
        ed-job-pipe l@ sys_close, drop ed-job-pipe 4 + l@ sys_close, drop
        ed-fork-restore @ ?dup if execute then
        s" cannot fork current image" errmsg! -2 throw
    then
    pid 0= if
        1 9 0 0 0 0 157 sys6 drop
        0 0 0 0 0 0 110 sys6 owner <> if 1 ed-fork-exit then
        0 0 0 0 0 0 109 sys6 drop ed-job-pipe l@ sys_close, drop
        ed-job-pipe 4 + l@ 1 sys_dup2, drop ed-job-pipe 4 + l@ 2 sys_dup2, drop
        ed-job-pipe 4 + l@ sys_close, drop a n ed-fork-detach 1 ed-fork-exit
    then
    pid pid 0 0 0 0 109 sys6 drop ed-job-pipe 4 + l@ sys_close, drop
    record 64 erase pid record ! ed-job-pipe l@ record 8 + ! 1 record 24 + !
    a record 40 + ! n record 48 + !
    ed-fork-restore @ ?dup if execute then
    ed-opened @ if record ed-job-description then pid ;

\ Keep launch failures inside the REPL, returning -1 instead of unwinding the editor.
: ed-fork-launch ( a n -- pid|-1 )
    ['] ed-fork-start catch dup if
        >r 2drop r> -2 = if @errmsg else s" cannot launch child command" then
        2dup ed-message type cr -1
    else drop then ;

\ Refill a continued block without executing the text being collected.
: ed-block-refill ( -- )
    0 >ACCEPT @d execute drop ;

\ Read a token for brace matching without changing the compiler's emission context.
: ed-block-token ( -- a n )
    {: | start :}
    begin
        >IN @d #TIB @d >= if ed-block-refill then
        'TIB @d >IN @d + c@ 32 <=
    while >IN @d 1+ >IN !d repeat
    >IN @d to start
    begin >IN @d #TIB @d < if 'TIB @d >IN @d + c@ 32 > else 0 then while >IN @d 1+ >IN !d repeat
    'TIB @d start + >IN @d start - ;

\ Skip string or comment contents without interpreting braces inside them.
: ed-block-delimited ( delimiter -- )
    {: delimiter :} begin
        >IN @d #TIB @d >= if ed-block-refill then
        'TIB @d >IN @d + c@ >IN @d 1+ >IN !d delimiter =
    until ;

\ Gather a balanced block from retained source, ignoring quoted text and comments.
: ed-block-source ( -- a n )
    {: | start level a n :} 'TIB @d >IN @d + to start 1 to level
    begin
        ed-block-token to n to a
        a n s" \" compare 0= if #TIB @d >IN !d else
            a n s" (" compare 0= if 41 ed-block-delimited else
                a n ed-source-string? if 34 ed-block-delimited else
                    a n s" [char]" compare 0= a n s" [']" compare 0= or if ed-block-token 2drop else
                        a n s" {" compare 0= if level 1+ to level then
                        a n s" }" compare 0= if level 1- to level level 0= if start a start - exit then then
                    then
                then
            then
        then
    again ;

\ Compile a background launch so surrounding scratch code keeps its normal execution order.
: { ( "source }" -- )
    ed-block-source swap lit-address, lit, ['] ed-fork-launch compile, drop ; immediate

\ Reject an unmatched closing delimiter without launching a child.
: } ( -- ) s" closing } has no matching {" dev-error ; immediate
