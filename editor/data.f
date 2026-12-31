\ Read the original opcode when a live one-shot trap temporarily replaces its byte.
: ed-code-byte ( address -- byte )
    {: address | record :} address c@ dup $cc <> if exit then drop
    16 0 do breakpoint-table i 16 * + to record record @ address = if
        record 8 + c@ unloop exit
    then loop $cc ;

\ Read a data-field target from the exact native create/value stub, without executing it.
: ed-entry-data ( entry -- address|0 )
    {: entry | pc shadow target :} entry @ >code to pc
    pc code-origin < pc 10 + code-limit > or if 0 exit then
    pc ed-code-byte $e8 <> pc 5 + ed-code-byte $e9 <> or if 0 exit then
    pc 1+ l@ $ffffffff and 32 dis.signed pc 5 + + to shadow
    pc 6 + l@ $ffffffff and 32 dis.signed pc 10 + + to target
    target ['] >dfa >code = target ['] @d >code = or target ['] !d >code = or 0= if 0 exit then
    shadow code-origin < shadow 19 + code-limit > or if 0 exit then
    shadow @ $ffffffffffffff00 and shadow ed-code-byte or $08c5834800458948 <> shadow 8 + w@ $b848 <> or
    shadow 18 + c@ $c3 <> or if 0 exit then
    shadow 10 + @ >dfa dup 1 ed-data? 0= if drop 0 then ;

\ Secondary data dictionary, independent of code execution tokens.
\ Records contain code entry, data-relative start, byte extent, flags, and kind.
\ Flag 1 means a declared size, flag 2 marks volatile data; kind 1=create, 2=value.
variable ed-data-dictionary

\ Number of populated allocation records.
variable ed-data-count

\ Allocated secondary dictionary capacity.
variable ed-data-capacity

\ Code dictionary frontier used by the current data index.
variable ed-data-last

\ Head name offset detects a rewound and subsequently reused temporary dictionary slot.
variable ed-data-last-name

\ Data frontier used to bound final inferred allocations.
variable ed-data-frontier

\ Volatile range registry used by the current entry flags.
variable ed-data-volatile-head

\ One temporary record for sorting without mutating code dictionary entries.
create ed-data-sort-record 40 allot

\ True while the memory sidebar displays named allocations rather than cell bytes.
variable ed-data-list-active

\ First visible named allocation in the memory sidebar.
variable ed-data-list-top

\ Optional substring filter for the named allocation browser.
create ed-data-filter 256 allot

\ Grow the secondary dictionary without imposing a named-allocation limit.
: ed-data-reserve ( -- )
    {: | capacity fresh :}
    ed-data-count @ ed-data-capacity @ < if exit then
    ed-data-capacity @ 2* 128 max to capacity capacity 40 * allocate throw to fresh
    ed-data-dictionary @ if
        ed-data-dictionary @ fresh ed-data-count @ 40 * move ed-data-dictionary @ free throw
    then fresh ed-data-dictionary ! capacity ed-data-capacity ! ;

\ Return the source word immediately before a data entry's name.
: ed-data-declarer ( entry -- address length )
    {: entry | finish start :} entry 16 + @ source-origin + to finish
    begin finish source-origin > if finish 1- c@ 32 <= else 0 then while finish 1- to finish repeat
    finish to start begin start source-origin > if start 1- c@ 32 > else 0 then while start 1- to start repeat
    start finish start - ;

\ Read one bounded token without changing the runtime parser.
: ed-data-token ( position finish -- next address length )
    {: position finish | start :}
    begin position finish < if position c@ 32 <= else 0 then while position 1+ to position repeat
    position to start begin position finish < if position c@ 32 > else 0 then while position 1+ to position repeat
    position start position start - ;

\ Recognize literal create initializers on the declaration line; other extents are inferred.
: ed-data-declared ( entry -- bytes known )
    {: entry | p finish a n bytes amount :}
    entry ed-data-declarer s" variable" compare 0= if cell -1 exit then
    entry ed-data-declarer s" value" compare 0= if cell -1 exit then
    entry 16 + @ entry 8 + @ + source-origin + to p p to finish
    begin finish source-origin >SOURCE @d + < if finish c@ 10 <> else 0 then while finish 1+ to finish repeat
    0 to bytes
    begin p finish < while
        p finish ed-data-token to n to a to p
        n 0= if bytes bytes 0> exit then
        a n s" \" compare 0= if bytes bytes 0> exit then
        a n s" data-volatile" compare 0= if bytes bytes 0> exit then
        a n number? 0= if drop 0 0 exit then to amount
        p finish ed-data-token to n to a to p
        a n s" allot" compare 0= if amount 0< if 0 0 exit then bytes amount + to bytes else
        a n s" ," compare 0= if bytes cell + to bytes else
        a n s" c," compare 0= if bytes 1+ to bytes else
        a n s" w," compare 0= if bytes 2 + to bytes else
        a n s" l," compare 0= if bytes 4 + to bytes else 0 0 exit then then then then then
    repeat bytes bytes 0> ;

\ Classify any overlap with registered volatile memory, including mixed allocations.
: ed-data-volatile? ( offset bytes -- flag )
    {: offset bytes | node start finish :}
    VOLATILE-DATA @d to node
    begin node while node >dfa dup 8 + @ to start dup 16 + @ start + to finish
        offset finish < offset bytes + start > and if drop -1 exit then @ to node
    repeat 0 ;

\ Compare records by start offset, retaining newest aliases first at equal addresses.
: ed-data-after? ( record other -- flag )
    {: record other :}
    record 8 + @ other 8 + @ > if -1 exit then
    record 8 + @ other 8 + @ = record @ other @ < and ;

\ Sort only the secondary index; the runtime code dictionary keeps its existing layout.
: ed-data-sort ( -- )
    {: | gap i j source target :} ed-data-count @ 2 / to gap
    begin gap 0> while
        gap to i begin i ed-data-count @ < while
            ed-data-dictionary @ i 40 * + ed-data-sort-record 40 move i to j
            begin j gap >= if
                ed-data-dictionary @ j gap - 40 * + ed-data-sort-record ed-data-after?
            else 0 then while
                ed-data-dictionary @ j gap - 40 * + to source
                ed-data-dictionary @ j 40 * + to target source target 40 move j gap - to j
            repeat ed-data-sort-record ed-data-dictionary @ j 40 * + 40 move i 1+ to i
        repeat gap 2 / to gap
    repeat ;

\ Bound unknown-size fields by the next distinct data start, retaining explicit extents.
: ed-data-extents ( -- )
    {: | record finish flags :}
    ed-data-count @ 0 ?do ed-data-dictionary @ i 40 * + to record
        record 24 + @ to flags
        flags 1 and 0= if
            >DATA @d to finish
            ed-data-count @ i 1+ ?do ed-data-dictionary @ i 40 * + 8 + @
                dup record 8 + @ > if to finish leave else drop then
            loop finish record 8 + @ - 0 max record 16 + !
        then
        record 16 + @ >DATA @d record 8 + @ - 0 max min record 16 + !
        record 8 + @ record 16 + @ ed-data-volatile? if 2 else 0 then
        flags 1 and or record 24 + !
    loop ;

\ Rebuild automatically after definitions, allocation growth, volatile changes, or debugger rewind.
: ed-data-refresh ( -- )
    {: | node address record bytes known :}
    ed-data-dictionary @ if
        ed-data-last @ >LAST @d = ed-data-last-name @ >LAST @d 16 + @ = and
        ed-data-frontier @ >DATA @d = and ed-data-volatile-head @ VOLATILE-DATA @d = and if exit then
    then
    0 ed-data-count ! >LAST @d to node
    begin node @ while
        node 8 + @ 0> if node ed-entry-data to address address if
            ed-data-reserve ed-data-dictionary @ ed-data-count @ 40 * + to record
            record 40 erase node record ! address 'DATA @d - record 8 + !
            node ed-data-declared to known to bytes bytes record 16 + ! known 1 and record 24 + !
            node @ >code 6 + l@ $ffffffff and 32 dis.signed node @ >code 10 + +
            ['] @d >code = if 2 else 1 then record 32 + !
            1 ed-data-count +!
        then then node 24 - to node
    repeat
    ed-data-sort ed-data-extents
    >LAST @d ed-data-last ! >LAST @d 16 + @ ed-data-last-name !
    >DATA @d ed-data-frontier ! VOLATILE-DATA @d ed-data-volatile-head ! ;

\ Resolve a particular code dictionary entry in the independent data dictionary.
: ed-data-entry ( entry -- record|0 )
    {: entry :} ed-data-refresh ed-data-count @ 0 ?do ed-data-dictionary @ i 40 * +
        dup @ entry = if unloop exit then drop
    loop 0 ;

\ Find the newest named data allocation without executing its getter.
: ed-data-find ( address length -- record|0 )
    {: address length | record best entry :} ed-data-refresh 0 to best
    ed-data-count @ 0 ?do ed-data-dictionary @ i 40 * + to record record @ to entry
        entry 8 + @ length = if
            entry 16 + @ source-origin + length address length compare 0= if
                best if entry best @ > if record to best then else record to best then
            then
        then
    loop best ;

\ Find the actual containing indexed region instead of naming every byte after the nearest start.
: ed-data-region ( address -- record|0 )
    {: address | offset record best :} ed-data-refresh address 'DATA @d - to offset 0 to best
    ed-data-count @ 0 ?do ed-data-dictionary @ i 40 * + to record
        record 8 + @ offset > if best unloop exit then
        offset record 8 + @ record 16 + @ + < if
            best if record 8 + @ best 8 + @ > if record to best then else record to best then
        then
    loop best ;

\ Return the allocation's named code entry for source navigation and pointer graphs.
: ed-data-owner ( address -- entry|0 ) ed-data-region dup if @ then ;

\ Filter names without borrowing the editable source search state.
: ed-data-match? ( record -- flag )
    {: record | a n pattern length :}
    ed-data-filter c@ to length length 0= if -1 exit then
    record @ dup 16 + @ source-origin + to a 8 + @ to n ed-data-filter 1+ to pattern
    n length < if 0 exit then n length - 1+ 0 ?do
        a i + length pattern length compare 0= if -1 unloop exit then
    loop 0 ;

\ Resolve a zero-based filtered row without retaining pointers across index refreshes.
: ed-data-list-entry ( index -- record|0 )
    {: index | record :} ed-data-refresh ed-data-count @ 0 ?do ed-data-dictionary @ i 40 * + to record
        record ed-data-match? if index 0= if record unloop exit then index 1- to index then
    loop 0 ;

\ Mark an indexed allocation volatile using the same registry used by image save.
: ed-data-mark-volatile ( record -- )
    {: record :} record 16 + @ 0> 0= s" named data has no allocated bytes" ?err
    record 8 + @ >dfa record 16 + @ volatile
    ed-data-refresh ;

\ Select the most recently defined named allocation, independent of address sorting.
: ed-data-latest ( -- record|0 )
    {: | best record :} ed-data-refresh 0 to best
    ed-data-count @ 0 ?do ed-data-dictionary @ i 40 * + to record
        best if record @ best @ > if record to best then else record to best then
    loop best ;

\ Count filtered allocation names so scrolling cannot leave an empty browser viewport.
: ed-data-match-count ( -- count )
    {: | count :} 0 to count ed-data-refresh ed-data-count @ 0 ?do
        ed-data-dictionary @ i 40 * + ed-data-match? if count 1+ to count then
    loop count ;

