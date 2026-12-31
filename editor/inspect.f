\ Native context, change watches, memory classification, and call edges.

\ Register snapshot at the native reader boundary, in Linux greg order.
create ed-registers 192 allot

\ Legacy x87 save area for the REPL floating stack.
create ed-floating 112 allot

\ Sixteen data-change watchpoints: address, length, enabled, old bytes.
create ed-watches 4608 allot

\ Access mode and counters per watch: mode, reads, writes, last IP, last address,
\ pending access kind, pending instruction, pending address. Modes: 1 change,
\ 2 read, 4 write, 6 read/write. Zero retains the default change mode.
create ed-watch-access 1024 allot

\ Heap snapshots for watches larger than the inline 256-byte snapshot.
create ed-watch-snapshots 128 allot

\ Resolve a watch's snapshot while preserving the existing fixed record layout.
: ed-watch-snapshot ( slot -- address )
    dup ed-watches - 288 / cells ed-watch-snapshots + @ dup if nip else drop 24 + then ;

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
    16 0 do ed-watches i 288 * + to slot slot @ 0= if
        n 256 > if n allocate throw else 0 then ed-watch-snapshots i cells + !
        i 64 * ed-watch-access + 64 erase
        a slot ! n slot 8 + ! 1 slot 16 + ! a slot ed-watch-snapshot n move i unloop exit
    then loop s" watch table is full" errmsg! -2 throw ;

\ Remove one zero-based watch slot without changing the watched data.
: ed-unwatch ( slot -- )
    dup 0< over 16 >= or s" invalid watch slot" ?err
    dup cells ed-watch-snapshots + dup @ ?dup if free throw then 0 swap !
    dup 64 * ed-watch-access + 64 erase 288 * ed-watches + 288 erase ;

\ Compare all enabled watches and refresh their saved bytes after any changes.
: ed-watch-check ( -- changed )
    {: | slot previous offset :}
    0 ed-watch-hit !
    16 0 do ed-watches i 288 * + to slot
        slot @ 0<> slot 16 + @ and
        ed-watch-access i 64 * + @ dup 0= swap 1 = or and if
            slot @ slot 8 + @ slot ed-watch-snapshot slot 8 + @ compare if
                i 1+ ed-watch-hit ! slot ed-watch-snapshot to previous 0 to offset
                begin offset slot 8 + @ < if
                    slot @ offset + c@ previous offset + c@ = else 0 then while offset 1+ to offset repeat
                slot @ offset + ed-watch-access i 64 * + 32 + !
                slot @ previous slot 8 + @ move
            then
        then
    loop ed-watch-hit @ 0<> ;

\ Validate a watch slot before accessing its metadata.
: ed-watch-slot ( index -- slot )
    dup 0< over 16 >= or s" invalid watch slot" ?err
    288 * ed-watches + dup @ 0= s" empty watch slot" ?err ;

\ Pause or resume a watch without losing its range or access counters.
: ed-watch-toggle ( index -- )
    ed-watch-slot dup 16 + @ 0= 1 and over 16 + !
    dup @ over ed-watch-snapshot rot 8 + @ move ;

\ Select change, read, write, or read/write tracking for a watch.
: ed-watch-mode! ( mode index -- )
    {: mode index :} index ed-watch-slot drop
    mode 1 = mode 2 = or mode 4 = or mode 6 = or 0= s" invalid watch mode" ?err
    mode ed-watch-access index 64 * + ! ;

\ Translate an x86 register number into Linux's saved general-register order.
: ed-xreg ( number -- value )
    dup 8 >= if 8 - cells else
        case 0 of 104 endof 1 of 112 endof 2 of 96 endof 3 of 88 endof
            4 of 120 endof 5 of 80 endof 6 of 72 endof 7 of 64 endof
        endcase
    then trap-registers + @ ;

\ Record overlap with an actual decoded operand, without dereferencing it.
: ed-access-range ( address length kind -- )
    {: address length kind | slot meta low high :}
    length 0> 0= if exit then
    16 0 do ed-watches i 288 * + to slot ed-watch-access i 64 * + to meta
        slot @ 0<> slot 16 + @ and if
            slot @ address max to low slot @ slot 8 + @ + address length + min to high
            low high < if
                meta 40 + dup @ kind or swap ! dis.start @ meta 48 + ! low meta 56 + !
            then
        then
    loop ;

\ Resolve the explicit ModR/M memory operand using the interrupted registers.
: ed-effective-address ( -- address )
    dis.displacement @
    dis.rip @ if dis.cursor @ + else dis.rm @ dup 0< if drop else ed-xreg + then then
    dis.index @ dup 0< if drop else ed-xreg dis.scale @ * + then ;

\ Classify a decoded memory operand as read (2), write (4), or both (6).
: ed-access-kind ( -- kind )
    dis.name @ dis.name.length @ s" cmp" compare 0=
    dis.name @ dis.name.length @ s" test" compare 0= or if 2 exit then
    dis.form @ operand.reg.rm = if 2 exit then
    dis.name @ dis.name.length @ s" mov" compare 0=
    dis.name @ dis.name.length @ s" movsd" compare 0= or
    dis.name @ dis.name.length @ s" movss" compare 0= or if 4 exit then
    dis.name @ dis.name.length @ s" set" compare 0= if 4 exit then
    dis.name @ dis.name.length @ s" fstp" compare 0=
    dis.name @ dis.name.length @ s" fistp" compare 0= or
    dis.name @ dis.name.length @ s" fnstcw" compare 0= or if 4 exit then
    dis.name @ dis.name.length @ s" fld" compare 0=
    dis.name @ dis.name.length @ s" fild" compare 0= or
    dis.name @ dis.name.length @ s" fldcw" compare 0= or
    dis.name @ dis.name.length @ s" call" compare 0= or
    dis.name @ dis.name.length @ s" jmp" compare 0= or
    dis.name @ dis.name.length @ s" mul" compare 0= or
    dis.name @ dis.name.length @ s" imul" compare 0= or
    dis.name @ dis.name.length @ s" div" compare 0= or
    dis.name @ dis.name.length @ s" idiv" compare 0= or if 2 exit then 6 ;

\ Forget operands which were not followed by a completed trace instruction.
: ed-access-reset ( -- )
    16 0 do 0 ed-watch-access i 64 * + 40 + ! loop ;

\ Decode the next native instruction before resuming, including string operands.
: ed-access-prepare ( -- )
    {: | pc n source dest :}
    ed-access-reset trap-registers 128 + @ to pc
    pc code-origin < pc code-limit >= or if exit then
    pc dis.cursor ! code-limit pc 15 + min dis.limit ! 0 dis.image ! dis.decode
    dis.form @ operand.byte = if exit then
    dis.opcode @ $a4 = dis.opcode @ $a6 = or dis.opcode @ $aa = or if
        dis.rep @ if 1 ed-xreg 0= if exit then then 1 to n
        6 ed-xreg to source 7 ed-xreg to dest
        dis.opcode @ $aa <> if source n 2 ed-access-range then
        dest n dis.opcode @ $a6 = if 2 else 4 then ed-access-range exit
    then
    dis.form @ operand.rm.reg = dis.form @ operand.reg.rm = or
    dis.form @ operand.rm.immediate = or dis.form @ operand.rm = or
    dis.form @ operand.rm.cl = or dis.mode @ 3 <> and dis.address.only @ 0= and if
        ed-effective-address dis.rm.width @ 7 + 8 / ed-access-kind ed-access-range
    then ;

\ Commit accesses only after the processor reports completion of one instruction.
: ed-access-complete ( -- hit )
    {: | meta kind mode hit :} 0 to hit
    16 0 do ed-watch-access i 64 * + to meta meta 40 + @ to kind
        kind if
            kind 2 and if 1 meta 8 + +! then kind 4 and if 1 meta 16 + +! then
            meta 48 + @ meta 24 + ! meta 56 + @ meta 32 + !
            meta @ to mode mode kind and if i 1+ to hit then
        then
    loop ed-access-reset hit ;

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
        ed-watch-check drop ed-access-prepare 0 ed-watch-steps ! 1 ed-watch-auto ! step
    else cont then ;

\ Step exactly one instruction even during a monitored run.
: ed-step ( -- ) 0 ed-watch-auto ! ed-watch-active @ if ed-access-prepare then step ;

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

