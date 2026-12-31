\ A persistent two-dimensional workspace of definition and allocation objects.

\ Previous selected node indexes; nodes themselves remain open on the canvas.
create ed-graph-trail 512 allot

\ Number of selected nodes in the Back trail.
variable ed-graph-depth

\ Selected canvas node, independent of its world position and camera.
variable ed-graph-selected

\ World coordinate at the viewport's left edge.
variable ed-graph-camera-x

\ World coordinate at the viewport's top edge.
variable ed-graph-camera-y

\ Fixed-point zoom: 1024 is normal size, bounded from 16 through 2048.
1024 value ed-graph-zoom

\ Request one overview after opening a fresh graph.
variable ed-graph-fit-pending

\ Request that the selected object be centered at readable size.
variable ed-graph-focus-pending

\ Per-node retained source start/end, wrapped rows, initialized flag, and data offset.
create ed-graph-info 20480 allot

\ Clickable source tokens: owning node, actual definition entry, source address, length.
create ed-graph-links 262144 allot

\ Number of collected source hyperlinks, bounded at 8192.
variable ed-graph-link-count

\ Source scanner mode: one records hyperlinks, two also opens immediate dependencies.
variable ed-graph-collect

\ Node whose source or native references are currently being inspected.
variable ed-graph-origin

\ Local names must not resolve to unrelated global words.
create ed-graph-locals 256 allot

\ Number of local names collected from the current retained definition.
variable ed-graph-local-count

\ Eight placement directions are computed rather than stored as mutable image data.
: ed-graph-direction ( index -- dx dy )
    {: index :} index 8 mod to index
    index 1 <= index 7 = or if 1 else index 3 >= index 5 <= and if -1 else 0 then then
    index 1 >= index 3 <= and if 1 else index 5 >= if -1 else 0 then then ;

\ Address a node's metadata without exposing its layout to callers.
: ed-graph-detail ( index -- record ) 40 * ed-graph-info + ;

\ Resolve a token to the dictionary version visible at its retained source position.
: ed-graph-resolve ( address length -- entry|0 )
    {: address length | node best offset :} 0 to best -1 to offset >LAST @d to node
    begin node @ while node 8 + @ length = if
        node 16 + @ dup address source-origin - <= swap offset > and if
            node 16 + @ source-origin + length address length compare 0= if
                node to best node 16 + @ to offset
            then
        then
    then node 24 - to node repeat best ;

\ Exclude local identifiers even when a global word has the same spelling.
: ed-graph-local? ( address length -- flag )
    {: address length | local :} ed-graph-local-count @ 0 ?do
        ed-graph-locals i 16 * + to local
        address length local @ local 8 + @ compare 0= if -1 unloop exit then
    loop 0 ;

\ Map allocation getters directly to their region, retaining exact versions for code words.
: ed-graph-entry-node ( entry -- index )
    dup ed-entry-data ?dup if nip dup ed-data-region ?dup if nip 8 + @ >dfa then
        1 1 ed-graph-node else 0 1 ed-graph-node then ;

\ Normalize interior pointers to the containing named data region.
: ed-graph-data ( address -- index )
    dup ed-data-region ?dup if nip 8 + @ >dfa then 1 1 ed-graph-node ;

\ Record each source occurrence once; repeated references share their destination node.
: ed-graph-link ( source length entry -- )
    {: source length entry | link :}
    ed-graph-link-count @ 0 ?do ed-graph-links i 32 * + to link
        link @ ed-graph-origin @ = link 16 + @ source = and if unloop exit then
    loop
    ed-graph-link-count @ 8192 >= if 1 ed-graph-truncated ! exit then
    ed-graph-links ed-graph-link-count @ 32 * + to link
    ed-graph-origin @ link ! entry link 8 + ! source link 16 + ! length link 24 + !
    1 ed-graph-link-count +! ;

\ A source word links either to its exact definition or directly to its named allocation.
: ed-graph-reference ( source length entry -- )
    {: source length entry :} source length entry ed-graph-link
    ed-graph-collect @ 2 = if ed-graph-origin @ entry ed-graph-entry-node ed-graph-edge then ;

\ Save the true source boundary, excluding blank scratch lines and the following definition.
: ed-graph-source-end! ( finish -- )
    ed-graph-origin @ ed-graph-detail 8 + ! ;

\ Scan retained tokens without executing code or changing the editable document.
: ed-graph-source ( entry -- )
    {: entry | p finish start length skip locals blank target :}
    entry 16 + @ source-origin + entry 8 + @ + to p entry ed-execution-source-end to finish
    0 to skip 0 to locals 0 to blank 0 ed-graph-local-count !
    begin p finish < while
        p c@ 32 <= if
            p c@ 10 = if blank if p ed-graph-source-end! exit then 1 to blank then p 1+ to p
        else
            0 to blank p to start
            begin p finish < if p c@ 32 > else 0 then while p 1+ to p repeat p start - to length
            start length s" \" compare 0= if p finish 10 ed-execution-skip to p 1 to blank else
            start length s" (" compare 0= if p finish 41 ed-execution-skip to p else
            length 2 = if start 1+ c@ 34 = else 0 then if
                start c@ dup 115 = over 122 = or over 99 = or swap 46 = or if
                    p finish 34 ed-execution-skip to p
                then
            else
                start length s" {:" compare 0= if 1 to locals else
                start length s" :}" compare 0= if 0 to locals else
                locals if
                    start length s" |" compare if ed-graph-local-count @ 16 < if
                        start ed-graph-locals ed-graph-local-count @ 16 * + !
                        length ed-graph-locals ed-graph-local-count @ 16 * + 8 + !
                        1 ed-graph-local-count +!
                    then then
                else skip if 0 to skip else
                    start length s" :" compare 0= if start ed-graph-source-end! exit then
                    start length s" [char]" compare 0= start length s" char" compare 0= or if 1 to skip then
                    start length ed-graph-local? 0= if
                        start length ed-graph-resolve to target target if start length target ed-graph-reference then
                    then
                then then then then
            then then then
        then
    repeat finish ed-graph-source-end! ;

\ Inspect live pointer cells only inside the first four complete cells of an allocation.
: ed-graph-data-pointers ( index -- )
    {: index | address finish record target :}
    ed-graph-nodes index 64 * + @ to address address 32 + to finish
    address ed-data-region to record record if
        record 8 + @ >dfa record 16 + @ + finish min to finish
    then
    begin address cell + finish <= address cell ed-data? and while
        address @ to target target 1 ed-data? if index target ed-graph-data ed-graph-edge then
        address cell + to address
    repeat ;

\ Include literal data addresses embedded in the selected word's native instructions.
: ed-graph-addresses ( entry -- )
    {: entry | pc finish next :} entry @ >code to pc pc ed-visible-end to finish
    begin pc finish < while
        pc dis.cursor ! finish dis.limit ! 0 dis.image ! dis.decode dis.cursor @ to next
        dis.form @ operand.reg.immediate = if
            dis.immediate @ dup 1 ed-data? if ed-graph-origin @ swap ed-graph-data ed-graph-edge else drop then
        then next to pc
    repeat ;

\ Use decoded calls only when source is unavailable, preserving canonical data objects.
: ed-graph-native ( index -- )
    {: index | node pc finish next target :} ed-graph-nodes index 64 * + to node
    node @ @ >code to pc pc ed-visible-end to finish
    begin pc finish < while
        pc dis.cursor ! finish dis.limit ! 0 dis.image ! dis.decode dis.cursor @ to next
        dis.form @ operand.target = dis.opcode @ $e8 = dis.opcode @ $e9 = or and if
            dis.immediate @ ed-label to target
            target if index target ed-graph-entry-node ed-graph-edge then
        then
        dis.form @ operand.reg.immediate = if
            dis.immediate @ dup 1 ed-data? if index swap ed-graph-data ed-graph-edge else drop then
        then next to pc
    repeat ;

\ Locate a byte in wrapped source while preserving physical newlines and tab stops.
: ed-graph-source-cell ( begin end -- column row )
    {: begin end | col row c :} 0 to col 0 to row
    end begin ?do i c@ to c c 10 = if 0 to col row 1+ to row else
        c 13 <> if c 9 = if col 4 + -4 and else col 1+ then to col
            col 60 >= if col 60 / row + to row col 60 mod to col then
        then
    then loop col row ;

\ Per-object preceding documentation: retained start/end and wrapped display rows.
create ed-graph-docs 12288 allot

\ Address one object's documentation span without changing its source metadata.
: ed-graph-documentation ( index -- record ) 24 * ed-graph-docs + ;

\ Strip one comment prefix and return its text plus the next physical line.
: ed-graph-doc-line ( position finish -- text bytes next )
    {: position finish | end next :} position to end
    begin end finish < if end c@ 10 <> else 0 then while end 1+ to end repeat
    end 1+ finish min to next
    begin position end < if position c@ 32 <= else 0 then while position 1+ to position repeat
    position end < if position c@ 92 = if position 1+ to position then then
    position end < if position c@ 32 = if position 1+ to position then then
    end position > if end 1- c@ 13 = if end 1- to end then then
    position end position - next ;

\ Count documentation rows with the transcript's word wrapping and tab stops.
: ed-graph-doc-line-rows ( text bytes -- rows )
    {: text bytes | used rows :} 0 to rows
    begin bytes 0> while text bytes 60 ed-wrap-row to used drop
        text used + to text bytes used - to bytes rows 1+ to rows
    repeat rows 1 max ;

\ Retain only the contiguous comment block immediately above this exact definition version.
: ed-graph-doc-initialize ( index -- )
    {: index | node record entry start finish p a n rows :}
    index ed-graph-documentation to record record 24 erase
    ed-graph-nodes index 64 * + to node
    node 8 + @ if node @ ed-data-owner else node @ then to entry
    entry 0= if exit then entry ed-execution-retained? 0= if exit then
    entry ed-entry-source dev-line-start to finish finish documented-start to start
    start finish >= if exit then
    start record ! finish record 8 + ! start to p 0 to rows
    begin p finish < while p finish ed-graph-doc-line to p to n to a
        a n ed-graph-doc-line-rows rows + to rows
    repeat rows record 16 + ! ;

\ Test one object's independent documentation disclosure state.
: ed-graph-doc-open? ( index -- flag ) 64 * ed-graph-nodes + 56 + @ 32 and 0<> ;

\ Height of a documentation block, including its always-visible disclosure row.
: ed-graph-doc-height ( index -- height )
    {: index | record :} index ed-graph-documentation to record
    record @ 0= if 0 exit then
    index ed-graph-doc-open? if record 16 + @ 20 * 32 + else 24 then ;

\ Keep source and memory rendering and hit testing below the same documentation block.
: ed-graph-content-offset ( index -- y ) ed-graph-doc-height 34 + ;

\ Resize only the selected card while preserving its position, links, and branch state.
: ed-graph-doc-toggle ( index -- )
    {: index | node height :} index ed-graph-documentation @ 0= if exit then
    index ed-graph-doc-height to height ed-graph-nodes index 64 * + to node
    node 56 + dup @ 32 xor swap ! index ed-graph-doc-height height - node 48 + +! ;

\ Initialize a definition's full source extent and card dimensions once.
: ed-graph-initialize ( index -- )
    {: index | node info entry begin finish saved mode :}
    index ed-graph-detail to info info 24 + @ if exit then
    ed-graph-nodes index 64 * + to node node @ to entry
    640 node 40 + !
    node 8 + @ if 284 node 48 + ! else
        entry ed-execution-retained? if
            entry ed-entry-source dev-line-start to begin begin info !
            ed-graph-origin @ to saved ed-graph-collect @ to mode
            index ed-graph-origin ! 1 ed-graph-collect ! entry ed-graph-source
            mode ed-graph-collect ! saved ed-graph-origin !
            info 8 + @ to finish
            finish begin > if begin finish ed-graph-source-cell nip 1+ else 1 then
            dup info 16 + ! 20 * 60 + 100 max node 48 + !
        else 100 node 48 + ! then
    then index ed-graph-doc-initialize index ed-graph-doc-height node 48 + +! 1 info 24 + ! ;

\ Test world rectangles with a clear margin so new objects do not cover existing ones.
: ed-graph-overlap? ( left right -- flag )
    {: left right :}
    left @ right @ right 16 + @ + 48 + <
    right @ left @ left 16 + @ + 48 + < and
    left 8 + @ right 8 + @ right 24 + @ + 48 + < and
    right 8 + @ left 8 + @ left 24 + @ + 48 + < and ;

\ Check a proposed position against every previously placed object.
: ed-graph-collision? ( index -- flag )
    {: index | node other :} ed-graph-nodes index 64 * + to node
    ed-graph-count @ 0 ?do i index <> if ed-graph-nodes i 64 * + to other
        other 56 + @ 2 and if node 24 + other 24 + ed-graph-overlap? if -1 unloop exit then then
    then loop 0 ;

\ Find free two-dimensional space around the origin without reflowing existing objects.
: ed-graph-place ( index -- )
    {: index | node anchor dx dy ring attempt :} ed-graph-nodes index 64 * + to node
    node 56 + @ 2 and if exit then
    ed-graph-nodes ed-graph-origin @ 64 * + to anchor
    index ed-graph-origin @ = if 0 node 24 + ! 0 node 32 + ! else
        0 to attempt begin
            attempt ed-graph-direction to dy to dx attempt 8 / 1+ to ring
            anchor 24 + @ anchor 40 + @ node 40 + @ - 2 / +
            dx anchor 40 + @ node 40 + @ + 160 + 2 / * ring * + node 24 + !
            anchor 32 + @ anchor 48 + @ node 48 + @ - 2 / +
            dy anchor 48 + @ node 48 + @ + 140 + 2 / * ring * + node 32 + !
            index ed-graph-collision? 0= if 2 node 56 + +! exit then
            attempt 1+ to attempt attempt 4096 >= if 1 ed-graph-truncated ! 2 node 56 + +! exit then
        again
    then 2 node 56 + +! ;

\ Test whether an object is reachable through an open branch or was opened independently.
: ed-graph-visible? ( index -- flag ) 64 * ed-graph-nodes + 56 + @ 8 and 0<> ;

\ Seed independently opened objects and propagate visibility only through expanded parents.
: ed-graph-visibility ( -- )
    {: | node edge target changed :}
    ed-graph-count @ 0 ?do ed-graph-nodes i 64 * + to node
        node 56 + @ dup 8 and - dup 4 and if 8 or then node 56 + !
    loop
    begin 0 to changed ed-graph-edge-count @ 0 ?do ed-graph-edges i 16 * + to edge
        ed-graph-nodes edge @ 64 * + to node
        node 56 + @ 9 and 9 = if edge 8 + @ to target target ed-graph-visible? 0= if
            8 ed-graph-nodes target 64 * + 56 + +! 1 to changed
        then then
    loop changed 0= until ;

\ A collapsed parent's arrows are hidden even if a shared destination remains visible.
: ed-graph-edge-visible? ( edge -- flag )
    {: edge :} ed-graph-nodes edge @ 64 * + 56 + @ 9 and 9 =
    edge 8 + @ ed-graph-visible? and ;

\ Keep explicitly opened objects as independent roots when another branch is collapsed.
: ed-graph-pin ( index -- )
    dup 0< if drop exit then 64 * ed-graph-nodes + 56 + dup @ 4 or swap ! ;

\ Initialize and place all newly opened objects, following bounded live pointer relationships.
: ed-graph-prepare ( -- )
    {: | index node :} 0 to index
    begin index ed-graph-count @ < while
        index ed-graph-initialize index ed-graph-place ed-graph-nodes index 64 * + to node
        node 8 + @ node 56 + @ 16 and 0= and if
            index ed-graph-data-pointers node 56 + dup @ 17 or swap !
        then index 1+ to index
    repeat ;

\ Expand a word in place; other opened definitions and their positions remain intact.
: ed-graph-grow ( index -- )
    {: index | node saved :} index 0< if exit then
    ed-graph-nodes index 64 * + to node node 56 + @ 1 and if exit then
    ed-graph-origin @ to saved index ed-graph-origin ! index ed-graph-initialize
    suspend-breakpoints
    node 8 + @ if index ed-graph-data-pointers else
        node @ ed-execution-retained? if 2 ed-graph-collect ! node @ ed-graph-source
            node @ ed-graph-addresses
        else index ed-graph-native then
    then node 56 + dup @ 17 or swap ! ed-graph-prepare
    trapped? 0= if rearm-breakpoints then saved ed-graph-origin ! ;

\ Collapse or expand relationships without deleting nodes, source links, or positions.
: ed-graph-branch-toggle ( index -- )
    {: index | node :} ed-graph-nodes index 64 * + to node
    node 56 + @ 1 and if -1 node 56 + +! else index ed-graph-grow then
    ed-graph-visibility ;

\ Select an existing object and retain a bounded trail of previous selections.
: ed-graph-select ( index -- )
    {: index | node entry :} index 0< if exit then
    index ed-graph-selected @ <> ed-graph-count @ 0> and if
        ed-graph-depth @ 64 = if ed-graph-trail 8 + ed-graph-trail 504 move 63 ed-graph-depth ! then
        ed-graph-selected @ ed-graph-trail ed-graph-depth @ cells + ! 1 ed-graph-depth +!
    then index ed-graph-selected ! ed-graph-nodes index 64 * + to node
    node 8 + @ if node @ ed-data-owner else node @ then to entry
    entry dup ed-graph-root ! ed-entry ! 1 ed-graph-active ! ;

\ Open a fresh canvas for a definition or a data allocation and request an overview.
: ed-graph-build ( entry -- )
    {: entry | index :} entry ed-graph-root ! entry ed-entry !
    0 ed-graph-count ! 0 ed-graph-edge-count ! 0 ed-graph-link-count ! 0 ed-graph-truncated !
    0 ed-graph-depth ! 0 ed-graph-selected ! 0 ed-graph-origin !
    ed-graph-docs 12288 erase
    ed-graph-info 20480 erase 0 ed-graph-camera-x ! 0 ed-graph-camera-y ! 1024 to ed-graph-zoom
    entry ed-graph-entry-node to index index ed-graph-pin index ed-graph-grow ed-graph-visibility
    1 ed-graph-fit-pending ! 0 ed-graph-focus-pending ! 1 ed-graph-active ! ;

\ Follow a source hyperlink without replacing any already opened object.
: ed-graph-follow ( owner entry -- index )
    {: owner entry | index saved :}
    ed-graph-origin @ to saved owner ed-graph-origin ! owner ed-graph-grow entry ed-graph-entry-node to index
    owner index ed-graph-edge ed-graph-prepare saved ed-graph-origin !
    index ed-graph-select index ed-graph-grow ed-graph-visibility 1 ed-graph-focus-pending ! index ;

\ Open or select an object without inventing a reference from an unrelated selection.
: ed-graph-open ( entry -- )
    {: entry | index saved :} ed-graph-count @ 0= if entry ed-graph-build else
        ed-graph-origin @ to saved ed-graph-selected @ ed-graph-origin !
        entry ed-graph-entry-node to index index ed-graph-pin ed-graph-prepare saved ed-graph-origin !
        index ed-graph-select index ed-graph-grow ed-graph-visibility 1 ed-graph-focus-pending !
    then ;

\ Restore the preceding selection without discarding the graph or its layout.
: ed-graph-back ( -- )
    ed-graph-depth @ if -1 ed-graph-depth +!
        ed-graph-trail ed-graph-depth @ cells + @ dup ed-graph-selected !
        dup ed-graph-visible? 0= if dup ed-graph-pin ed-graph-visibility then
        ed-graph-nodes swap 64 * + dup 8 + @ if @ ed-data-owner else @ then
        dup ed-graph-root ! ed-entry ! 1 ed-graph-focus-pending !
    then ;

\ Refresh materialized relationships while retaining collapsed states and world positions.
: ed-graph-refresh ( -- )
    {: | count node expanded :} ed-graph-count @ to count
    0 ed-graph-edge-count ! 0 ed-graph-link-count ! 0 ed-graph-truncated !
    ed-graph-info 20480 erase count 0 ?do i ed-graph-initialize loop
    count 0 ?do ed-graph-nodes i 64 * + to node node 56 + @ 16 and if
        node 56 + @ 1 and to expanded expanded if -1 node 56 + +! then
        i ed-graph-grow expanded 0= if -1 node 56 + +! then
    then loop ed-graph-visibility ;

\ Select the actual retained definition version when the source buffer still contains it.
: ed-graph-locate ( entry -- )
    {: entry | position :} entry ed-execution-definition to position
    position 0< if entry ed-locate exit then
    entry ed-call-map position ed-cursor ! position ed-current-documentation ed-top !
    0 ed-focus ! 0 ed-mode ! 0 ed-reference-active !
    s" Definition: " ed-message entry 16 + @ source-origin + entry 8 + @ ed-status+ ;

\ Show source for the same word that owns the selected graph representation.
: ed-graph-text ( -- )
    ed-graph-active @ if ed-graph-root @ dup 0= s" selected allocation has no named source" ?err
        ed-graph-locate
    then 0 ed-graph-active ! ;

\ Resolve the definition at the editing cursor when switching from source to graph.
: ed-graph-toggle ( -- )
    ed-graph-active @ if ed-graph-text else
        ed-entry @ ?dup if
            dup ed-execution-retained? if
                dup ed-execution-definition ed-cursor @ ed-bol = if ed-graph-open exit then
            then drop
        then
        ed-cursor @ ed-line-entry dup 0= if drop ed-entry @ then
        dup 0= s" select a word before opening its graph" ?err ed-graph-open
    then ;

