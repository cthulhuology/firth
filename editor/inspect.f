\ Native context, change watches, memory classification, and call edges.

\ Register snapshot at the native reader boundary, in Linux greg order.
create ed-registers 192 allot

\ Legacy x87 save area for the REPL floating stack.
create ed-floating 112 allot

\ Sixteen data-change watchpoints: address, length, enabled, old bytes.
create ed-watches 4608 allot

\ True during an explicitly monitored native execution.
variable ed-watch-active

\ True when trace stops may automatically continue.
variable ed-watch-auto

\ Recognize the initial monitored-run trap.
variable ed-watch-start

\ Execution token requested by watch-run.
variable ed-watch-xt

\ Instructions traced since the last visible stop.
variable ed-watch-steps

\ Maximum instructions between visible monitored stops.
variable ed-watch-budget

\ One-based index of the changed watch, or zero.
variable ed-watch-hit

\ Dictionary entry selected for source and call navigation.
variable ed-entry

\ First data byte shown in the memory panel.
variable ed-memory

\ Cached direct outgoing or incoming call map.
create ed-calls 65536 allot

\ Bytes in the cached call map.
variable ed-calls-length

\ Nonzero bounded panel text destination.
variable ed-sink

\ Bytes written into the current panel text sink.
variable ed-sink-length

\ Reusable panel text formatting buffer.
create ed-panel 65536 allot

\ Scroll through cached call edges without dropping their text.
variable ed-call-scroll

\ Number of text rows available to the three stack views in the current window.
variable ed-stack-rows

\ Leave room for all eight x87 registers while sharing remaining rows between stacks.
: ed-data-rows ( -- n )
    ed-stack-rows @ if ed-stack-rows @ 14 - 2* 3 / 1 max 6 min else 4 then ;

\ Use the remaining stack panel rows for native return addresses.
: ed-return-rows ( -- n )
    ed-stack-rows @ if ed-stack-rows @ 14 - ed-data-rows - 1 max 8 min else 3 then ;


\ Scroll offset shared by the data and return stack panel slices.
variable ed-stack-scroll

\ Last stopped instruction displayed in source navigation.
variable ed-last-stop

\ Return true only for bytes in the allocated Firth data space.
: ed-data? ( a n -- flag )
    {: | a n :}
    to n to a n 0> a 'DATA @d >= and
    a 'DATA @d - >DATA @d <= and
    n >DATA @d a 'DATA @d - - <= and ;

\ Classify one data byte using the runtime's registered volatile ranges.
: ed-volatile? ( a -- flag )
    {: | offset node :}
    'DATA @d - to offset VOLATILE-DATA @d to node
    begin node while
        node >dfa dup 8 + @ offset <= swap dup 8 + @ swap 16 + @ + offset > and if -1 exit then
        node >dfa @ to node
    repeat 0 ;

\ Add a bounded data-change watch and snapshot its initial bytes.
: ed-watch ( a n -- slot )
    {: | a n slot :}
    to n to a
    a n ed-data? 0= s" watch is outside allocated Firth data" ?err
    n 256 > s" a watch may span at most 256 bytes" ?err
    16 0 do ed-watches i 288 * + to slot slot @ 0= if
        a slot ! n slot 8 + ! 1 slot 16 + ! a slot 24 + n move i unloop exit
    then loop s" watch table is full" errmsg! -2 throw ;

\ Remove one zero-based watch slot without changing the watched data.
: ed-unwatch ( slot -- )
    dup 0< over 16 >= or s" invalid watch slot" ?err 288 * ed-watches + 288 erase ;

\ Compare all enabled watches and refresh their saved bytes after any changes.
: ed-watch-check ( -- changed )
    {: | slot :}
    0 ed-watch-hit !
    16 0 do ed-watches i 288 * + to slot
        slot @ 0<> slot 16 + @ and if
            slot @ slot 8 + @ slot 24 + slot 8 + @ compare if
                i 1+ ed-watch-hit ! slot @ slot 24 + slot 8 + @ move
            then
        then
    loop ed-watch-hit @ 0<> ;

\ Execute a word with instruction-level data-change detection, then stop once more.
: watch-run ( xt -- )
    trapped? s" watch-run requires a running REPL" ?err
    ed-watch-xt ! 1 ed-watch-active ! 1 ed-watch-auto ! 1 ed-watch-start !
    0 ed-watch-steps ! ed-watch-budget @ 0= if 100000 ed-watch-budget ! then
    trap ed-watch-xt @ execute 0 ed-watch-active ! ;

\ Continue a suspended program, retaining instruction tracing for an active watch run.
: ed-continue ( -- )
    trapped? 0= s" no suspended program" ?err
    ed-watch-active @ if
        ed-watch-check drop 0 ed-watch-steps ! 1 ed-watch-auto ! step
    else cont then ;

\ Step exactly one instruction even during a monitored run.
: ed-step ( -- ) 0 ed-watch-auto ! step ;

\ Stop monitoring and abandon the interrupted REPL command safely.
: ed-abort ( -- ) 0 ed-watch-active ! 0 ed-watch-auto ! abort-trap ;

\ Route ordinary formatting either into a bounded panel or the complete transcript.
: ed-output ( a n fd -- )
    dup 2 = if ed-compile-failed 0 ed-evaluating ! 0 ed-replay ! then drop dup 0> 0= if 2drop exit then ed-sink @ if
        65536 ed-sink-length @ - min dup >r
        ed-sink @ ed-sink-length @ + swap move r> ed-sink-length +!
    else ed-log+ then ;

\ Begin formatting a panel without affecting the command transcript.
: ed-format ( a -- ) ed-sink ! 0 ed-sink-length ! ;

\ Finish panel formatting and resume transcript capture.
: ed-formatted ( -- a n ) ed-sink @ ed-sink-length @ 0 ed-sink ! ;

\ Find a dictionary label exactly at an instruction address.
: ed-label ( address -- entry|0 )
    {: | address :}
    to address >LAST @d begin dup @ while dup @ >code address = over 8 + @ 0> and if exit then 24 - repeat drop 0 ;

\ Resolve the closest visible dictionary label preceding an instruction address.
: ed-nearest ( address -- entry|0 )
    {: address | best delta node :}
    0 to best -1 1 rshift to delta >LAST @d to node
    begin node @ while
        address node @ >code - dup 0< 0= over delta < and node 8 + @ 0> and if
            to delta node to best
        else drop then node 24 - to node
    repeat best ;

\ Name a code location by its nearest preceding visible dictionary label.
: ed-symbol ( address -- )
    {: address | entry delta :} address ed-nearest to entry
    entry if entry .name address entry @ >code - to delta
        delta if 43 emit delta . then
    else address 16 .hex then ;

\ Open the complete retained system source for editing and global navigation.
: ed-system-source ( -- )
    source-origin >SOURCE @d ed-text 1 ed-system-buffer ! ed-mark-live ;

\ Navigate within the complete system source instead of isolating one definition.
: ed-browse ( entry -- )
    {: entry | position :}
    entry 16 + @ source-origin + source-location
    dev-line-start documented-start source-origin - to position
    ed-system-buffer @ ed-length @ >SOURCE @d <> or if ed-system-source then
    entry ed-entry ! position ed-cursor ! position ed-bol ed-top ! ;

\ Cache actual direct call and tail-call edges for one compiled definition.
: ed-call-map ( entry -- )
    {: | address :}
    0 ed-call-scroll ! dup ed-entry ! @ >code to address
    ed-calls ed-format s" Direct native calls / tail calls: " type address ed-symbol cr
    address dis.cursor ! address word-end dis.limit ! 0 dis.image !
    begin dis.cursor @ dis.limit @ < while
        dis.decode
        dis.opcode @ $e8 = dis.opcode @ $e9 = or dis.form @ operand.target = and if
            dis.immediate @ ed-label dup if
                dis.start @ 16 .hex s"  -> " type .name cr
            else drop then
        then
    repeat ed-formatted nip ed-calls-length ! ;

\ Cache incoming direct edges across the entire live native code segment.
: ed-caller-map ( entry -- )
    {: | address :}
    0 ed-call-scroll ! dup ed-entry ! @ >code to address
    ed-calls ed-format s" Incoming native calls / tail calls: " type address ed-symbol cr
    code-origin dis.cursor ! code-limit dis.limit ! 0 dis.image !
    begin dis.cursor @ dis.limit @ < while
        dis.decode dis.form @ operand.target = if
            dis.opcode @ $e8 = dis.opcode @ $e9 = or dis.immediate @ address = and if
                dis.start @ ed-symbol s"  -> " type address ed-symbol cr
            then
        then
    repeat ed-formatted nip ed-calls-length ! ;

\ Print every installed breakpoint and change watch.
: ed-debug-list ( -- )
    {: | slot :}
    s" BREAKPOINTS (one-shot)" type cr breaks cr s" DATA CHANGE WATCHES" type cr
    16 0 do ed-watches i 288 * + to slot slot @ if
        i . slot @ 16 .hex space slot 8 + @ .
        ed-watch-hit @ i 1+ = if s" CHANGED" type then cr
    then loop ;

\ Print every available row byte with its independent volatile marker, including tails.
: ed-memory-view ( -- )
    {: | a n :}
    s" DATA SPACE  V=volatile .=saved" type cr
    ed-memory @ 'DATA @d max 'DATA @d >DATA @d + 1- min ed-memory !
    8 0 do ed-memory @ i 8 * + to a
        'DATA @d >DATA @d + a - 8 min 0 max to n
        n if
            a 'DATA @d - 8 .hex space
            8 0 do i n < if a i + c@ 2 .hex space else s"    " type then loop space
            n 0 do a i + ed-volatile? if 86 else 46 then emit loop cr
        then
    loop ;

\ Select either the interrupted kernel context or the latest REPL boundary snapshot.
: ed-context ( -- a ) trapped? if trap-registers else ed-registers then ;

\ Print all sixteen native general registers and the instruction pointer.
: ed-register-view ( -- )
    s" REGISTERS " type trapped? if s" STOPPED" else s" REPL boundary" then type cr
    17 0 do
        s" r8  r9  r10 r11 r12 r13 r14 r15 rdi rsi rbp rbx rdx rax rcx rsp rip " drop
        i 4 * + 4 type ed-context i cells + @ 16 .hex cr
    loop ;

\ Print the preserved data stack, with the current top at the bottom of its slice.
: ed-data-view ( -- )
    {: | n base :}
    ed-context 80 + @ trapped? if 24 debug-cell @ else DS0 @d then - 8 / to n
    trapped? if 24 debug-cell @ to base else DS0 @d to base n 1- to n then
    n 0< n |STACK| |PAGE| * 8 / > or if s" invalid saved data stack" type cr exit then
    s" depth " type n . cr
    n ed-stack-scroll @ - 0 max dup ed-stack-rows @ 1- 1 max - 0 max ?do
        i . i n 1- = trapped? and if ed-context 104 + @ else base i 1+ cells + @ then . cr
    loop ;

\ Print preserved return addresses and their native dictionary names.
: ed-return-view ( -- )
    {: | a finish :}
    ed-context 120 + @ to a trapped? if 32 debug-cell @ else RS0 @d then to finish
    a finish |STACK| |PAGE| * - < a finish > or if s" invalid saved return stack" type cr exit then
    ed-stack-rows @ 0 do a i ed-stack-scroll @ + cells + finish < if
        a i ed-stack-scroll @ + cells + @ dup 16 .hex space
        dup code-origin >= over code-limit < and if ed-symbol else drop then cr
    then loop ;

\ Format both integer stacks for transcript inspection and existing extensions.
: ed-stack-view ( -- )
    s" DATA STACK (bottom -> top)" type cr ed-data-view
    cr s" RETURN / CALL STACK (top first)" type cr ed-return-view ;

