\ Interactive breakpoint state, data-target mapping, and bounded call/data graphs.

\ Keep disabled and hit breakpoints visible: entry, code address, enabled,
\ source position, document identity, revision. Runtime traps remain one-shot.
create ed-breakpoints 768 allot

\ Show the graph in the source workspace while retaining the transcript and input.
variable ed-graph-active

\ Graph nodes: entry/address, kind (0 code / 1 data), depth, world rectangle, flags.
\ Flags: 1 expanded, 2 positioned, 4 independent root, 8 visible, 16 inspected, 32 documentation open.
create ed-graph-nodes 32768 allot

\ Number of populated graph nodes, bounded at 512.
variable ed-graph-count

\ Graph edges contain source and target node indexes, bounded at 2048.
create ed-graph-edges 32768 allot

\ Number of graph edges.
variable ed-graph-edge-count

\ Indicate that the bounded graph has omitted additional nodes or edges.
variable ed-graph-truncated

\ Retain graph root independently of source selection.
variable ed-graph-root

\ Remember one selected memory cell for watch, pointer, and graph controls.
variable ed-memory-selected

\ Retain a bounded memory navigation trail for pointer following.
create ed-memory-trail 512 allot

\ Number of addresses in the pointer navigation trail.
variable ed-memory-depth

\ Find an existing source breakpoint by actual native address.
: ed-break-find ( address -- record|0 )
    {: address :} 16 0 do ed-breakpoints i 48 * + dup @ if
        dup 8 + @ address = if unloop exit then
    then drop loop 0 ;

\ Test whether the runtime still owns a breakpoint, including suspended patches.
: ed-break-armed? ( address -- flag )
    {: address :} 16 0 do breakpoint-table i 16 * + @ address = if -1 unloop exit then loop 0 ;

\ Reserve a record for a definition without discarding disabled markers.
: ed-break-record ( entry -- record )
    {: entry | record :} entry @ >code ed-break-find dup if exit then drop
    16 0 do ed-breakpoints i 48 * + to record record @ 0= if
        entry record ! entry @ >code record 8 + ! -1 record 24 + ! record unloop exit
    then loop s" source breakpoint table is full; clear an unused marker" errmsg! -2 throw ;

\ Enable a one-shot breakpoint and retain its definition for source markers.
: ed-break-set ( entry -- )
    {: entry | record :} entry ed-break-record to record
    record 8 + @ break-at 1 record 16 + ! 0 record 32 + ! ;

\ Clear both the runtime trap and its source marker.
: ed-break-clear ( entry -- )
    @ >code dup unbreak-at ed-break-find ?dup if 48 erase then ;

\ Toggle a retained breakpoint, creating it on the first click.
: ed-break-toggle ( entry -- )
    {: entry | record :} entry @ >code ed-break-find to record
    record if record 16 + @ if record 8 + @ unbreak-at 0 record 16 + ! exit then then
    entry ed-break-set ;

\ Clear all source markers and all native breakpoint patches together.
: ed-break-clear-all ( -- ) unbreak-all ed-breakpoints 768 erase ;

\ Follow a recompiled definition's newest code while retaining its marker state.
: ed-break-rebind ( record -- )
    {: record | entry newest enabled :} record @ to entry
    entry 16 + @ source-origin + entry 8 + @ dev-find to newest
    newest 0= newest entry = or if exit then
    newest ed-current-definition 0< if exit then
    record 8 + @ ed-break-armed? to enabled record 8 + @ unbreak-at
    newest record ! newest @ >code record 8 + ! 0 record 32 + !
    enabled if record 8 + @ break-at then ;

\ Import terminal breakpoints and keep a consumed one-shot marker disabled.
: ed-break-sync ( -- )
    {: | record entry :}
    16 0 do breakpoint-table i 16 * + @ dup if
        dup ed-break-find 0= if ed-label to entry entry if entry ed-break-record drop then else drop then
    else drop then loop
    16 0 do ed-breakpoints i 48 * + to record record @ if
        record ed-break-rebind
        record 8 + @ ed-break-armed? 1 and record 16 + !
        record 32 + @ ed-document-id @ <> record 40 + @ ed-revision @ <> or if
            record @ ed-current-definition record 24 + !
            ed-document-id @ record 32 + ! ed-revision @ record 40 + !
        then
    then loop ;

\ Find a marker on one physical source line, including disabled breakpoints.
: ed-break-line ( position -- record|0 )
    {: position :} 16 0 do ed-breakpoints i 48 * + dup @ if
        dup 24 + @ position = if unloop exit then
    then drop loop 0 ;

\ Resolve a source line to its containing colon or native definition.
: ed-line-entry ( position -- entry|0 )
    {: position | p finish start :} position ed-bol to position
    begin
        position to p position ed-eol to finish
        begin p finish < if ed-buffer p + c@ 32 <= else 0 then while p 1+ to p repeat
        p to start begin p finish < if ed-buffer p + c@ 32 > else 0 then while p 1+ to p repeat
        ed-buffer start + p start - s" :" compare 0=
        ed-buffer start + p start - s" def" compare 0= or if
            begin p finish < if ed-buffer p + c@ 32 <= else 0 then while p 1+ to p repeat
            p to start begin p finish < if ed-buffer p + c@ 32 > else 0 then while p 1+ to p repeat
            ed-buffer start + p start - dev-find exit
        then
        position 0= if 0 exit then position 1- ed-bol to position
    again ;

\ Resolve a click to a real compiled word boundary; instructions lack line metadata.
: ed-source-break ( position clear -- )
    {: position clear | entry :}
    position ed-line-entry to entry entry 0= s" no compiled definition at this line" ?err
    entry ed-current-definition 0< s" source differs from compiled definition; compile it first" ?err
    clear if entry ed-break-clear else entry ed-break-toggle then
    s" Breakpoint: left click on/off, right click clears; stops once per enable" ed-message ;

\ Navigate to allocated data and retain the previous viewport for Back.
: ed-data-go ( address -- )
    dup 1 ed-data? 0= s" target is outside allocated Firth data" ?err
    ed-memory-depth @ 64 = if
        ed-memory-trail 8 + ed-memory-trail 504 move 63 ed-memory-depth !
    then ed-memory @ ed-memory-trail ed-memory-depth @ cells + ! 1 ed-memory-depth +!
    dup ed-memory ! ed-memory-selected ! ;

\ Follow a full native pointer stored in an allocated data cell.
: ed-data-follow ( cell-address -- )
    dup cell ed-data? 0= s" selected row is not a complete data cell" ?err @ ed-data-go ;

\ Return to the preceding memory viewport.
: ed-data-back ( -- )
    ed-memory-depth @ if -1 ed-memory-depth +!
        ed-memory-trail ed-memory-depth @ cells + @ dup ed-memory ! ed-memory-selected !
    then ;

\ Find a watch covering a selected data byte.
: ed-watch-at ( address -- index|-1 )
    {: address | slot :} 16 0 do ed-watches i 288 * + to slot slot @ if
        address slot @ >= address slot @ slot 8 + @ + < and if i unloop exit then
    then loop -1 ;

\ Toggle or create a cell watch directly from the memory browser.
: ed-data-watch ( address clear -- )
    {: address clear | index :} address ed-watch-at to index
    index 0< if clear 0= if address 'DATA @d >DATA @d + address - cell min ed-watch drop then
    else clear if index ed-unwatch else index ed-watch-toggle then then ;

\ Cycle the selected watch through change, read, write, and read/write modes.
: ed-data-mode ( address -- )
    {: address | index mode :} address ed-watch-at to index
    index 0< if address 'DATA @d >DATA @d + address - cell min ed-watch to index then
    ed-watch-access index 64 * + @ to mode
    mode 1 <= if 2 else mode 2 = if 4 else mode 4 = if 6 else 1 then then then
    index ed-watch-mode! ;

\ Open a named allocation directly, preserving its declared extent for the browser.
: ed-data-open ( record -- )
    {: record :} record 16 + @ 0> 0= s" named data has no allocated bytes" ?err
    record 8 + @ >dfa ed-data-go 0 ed-data-list-active !
    s" Data: " ed-message record @ dup 16 + @ source-origin + swap 8 + @ ed-status+
    s"  (" ed-status+ record 16 + @ unsigned-text ed-status+ s"  bytes)" ed-status+ ;

\ Watch all or a selected prefix of an indexed allocation and display its memory.
: ed-data-watch-name ( record bytes -- slot )
    {: record bytes | slot :}
    bytes 0= if record 16 + @ to bytes then
    bytes 0> bytes record 16 + @ <= and 0= s" watch length is outside this allocation" ?err
    record 8 + @ >dfa bytes ed-watch to slot
    record ed-data-open s" ; watch slot " ed-status+ slot unsigned-text ed-status+ slot ;

\ Clear watches overlapping a named allocation without guessing a slot number.
: ed-data-unwatch-name ( record -- )
    {: record | a finish slot :} record 8 + @ >dfa to a a record 16 + @ + to finish
    16 0 do ed-watches i 288 * + to slot slot @ if
        slot @ finish < slot @ slot 8 + @ + a > and if i ed-unwatch then
    then loop ;

\ Reveal the actual accessed or first changed byte rather than the start of a large watch.
: ed-watch-display ( -- )
    {: | index slot address :} ed-watch-hit @ 1- to index index 0< index 16 >= or if exit then
    ed-watches index 288 * + to slot slot @ 0= if exit then
    ed-watch-access index 64 * + 32 + @ to address
    address slot @ < address slot @ slot 8 + @ + >= or if slot @ to address then
    address dup ed-memory ! ed-memory-selected ! 0 ed-data-list-active ! ;

\ Filter the secondary dictionary without disturbing source search or the command line.
: ed-data-browse ( address length -- )
    255 min dup ed-data-filter c! ed-data-filter 1+ swap move
    0 ed-data-list-top ! 1 ed-data-list-active ! ed-data-refresh ;

\ Bound one definition by visible labels, avoiding hidden local helper entries.
: ed-visible-end ( address -- end )
    {: address | node finish pc :} code-limit to finish >LAST @d to node
    begin node @ while node 8 + @ 0> if node @ >code to pc
        pc address > pc finish < and if pc to finish then
    then node 24 - to node repeat finish ;

\ Add a unique code or data node, preserving the shallowest first-discovered depth.
: ed-graph-node ( key kind depth -- index|-1 )
    {: key kind depth | node :}
    ed-graph-count @ 0 ?do ed-graph-nodes i 64 * + to node
        node @ key = node 8 + @ kind = and if i unloop exit then
    loop
    ed-graph-count @ 512 >= if 1 ed-graph-truncated ! -1 exit then
    ed-graph-nodes ed-graph-count @ 64 * + to node node 64 erase
    key node ! kind node 8 + ! depth node 16 + ! 1 ed-graph-count +! ed-graph-count @ 1- ;

\ Add a unique directed edge without overrunning the graph buffers.
: ed-graph-edge ( from-index target-index -- )
    {: origin target | edge :} target 0< if exit then
    ed-graph-edge-count @ 0 ?do ed-graph-edges i 16 * + to edge
        edge @ origin = edge 8 + @ target = and if unloop exit then
    loop
    ed-graph-edge-count @ 2048 >= if 1 ed-graph-truncated ! exit then
    ed-graph-edges ed-graph-edge-count @ 16 * + to edge origin edge ! target edge 8 + !
    1 ed-graph-edge-count +! ;

