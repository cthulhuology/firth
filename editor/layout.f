\ Responsive workspace geometry and word-wrapped transcript indexing.

\ Rectangles contain pixel x, y, width, and height.
create ed-source-box 32 allot

\ Source text viewport inside the source workspace, excluding its shared mode footer.
create ed-source-text-box 32 allot

\ Native disassembly viewport, visible beside or below stopped source.
create ed-instruction-box 32 allot

\ Main transcript rectangle.
create ed-history-box 32 allot

\ Editor mode and document footer inside the source panel.
create ed-mode-box 32 allot

\ Persistent command input inside the transcript panel.
create ed-repl-box 32 allot

\ Narrow register inspector rectangle.
create ed-register-box 32 allot

\ Independent data stack rectangle.
create ed-data-box 32 allot

\ Independent return stack rectangle.
create ed-return-box 32 allot

\ Independent floating stack rectangle.
create ed-float-box 32 allot

\ Sidebar data-space rectangle.
create ed-memory-box 32 allot

\ Sidebar call-flow rectangle.
create ed-calls-box 32 allot

\ Sidebar breakpoint rectangle.
create ed-break-box 32 allot

\ Source share of the main workspace, adjustable by dragging its divider.
variable ed-source-share

\ True while dragging the workspace divider.
variable ed-dragging

\ Breakpoint and watch table scrollback.
variable ed-break-scroll

\ Source horizontal scroll in display columns.
variable ed-source-left

\ Temporary text viewport origin; zero outside source rendering.
variable ed-text-left

\ Heap array of visual transcript rows, each containing offset and byte count.
variable ed-wrap-index

\ Allocated visual-row slots.
variable ed-wrap-capacity

\ Indexed visual transcript rows.
variable ed-wrap-count

\ Transcript length used to construct the visual-row index.
variable ed-wrap-length

\ Column width used to construct the visual-row index.
variable ed-wrap-cols

\ Store a rectangle without borrowing the program's return stack.
: ed-rectangle ( x y w h rect -- )
    {: x y w h rect :} x rect ! y rect 8 + ! w rect 16 + ! h rect 24 + ! ;

\ Unpack a panel rectangle.
: ed-rectangle@ ( rect -- x y w h )
    {: rect :} rect @ rect 8 + @ rect 16 + @ rect 24 + @ ;

\ Test a mouse position against one actual panel rectangle.
: ed-inside ( x y rect -- flag )
    {: x y rect :}
    x rect @ >= x rect @ rect 16 + @ + < and
    y rect 8 + @ >= and y rect 8 + @ rect 24 + @ + < and ;

\ Keep debugger columns bounded while granting the transcript a useful workspace.
: ed-layout ( width height -- )
    {: width height | sidebar nav rail x rx h split sh :}
    width 45 * 100 / 640 max 760 min to sidebar
    sidebar 58 * 100 / to nav sidebar nav - 8 - to rail
    width sidebar - 12 - to x x nav + 8 + to rx height 52 - to h
    ed-source-share @ dup 20 < swap 80 > or if 50 ed-source-share ! then
    width 2600 >= if
        x 24 - ed-source-share @ * 100 / to split
        12 12 split h ed-source-box ed-rectangle
        split 20 + 12 x split - 28 - h ed-history-box ed-rectangle
    else
        h 8 - ed-source-share @ * 100 / to split
        12 12 x 20 - split ed-source-box ed-rectangle
        12 split 20 + x 20 - h split - 8 - ed-history-box ed-rectangle
    then
    x 12 nav h 3 / ed-memory-box ed-rectangle
    x h 3 / 20 + nav h 3 / 8 - ed-calls-box ed-rectangle
    x h 3 / 2* 20 + nav h h 3 / 2* - 8 - ed-break-box ed-rectangle
    h 628 - 2 / 72 max to sh
    rx 12 rail 392 ed-register-box ed-rectangle
    rx 412 rail sh ed-data-box ed-rectangle
    rx sh 420 + rail sh ed-return-box ed-rectangle
    rx sh 2* 428 + rail h sh 2* - 416 - ed-float-box ed-rectangle
    ed-source-box @ ed-source-box 8 + @ ed-source-box 24 + @ + 26 -
    ed-source-box 16 + @ 26 ed-mode-box ed-rectangle
    ed-history-box @ ed-history-box 8 + @ ed-history-box 24 + @ + 26 -
    ed-history-box 16 + @ 26 ed-repl-box ed-rectangle
    ed-source-box @ ed-source-box 8 + @ ed-source-box 16 + @
    ed-source-box 24 + @ 26 - ed-source-text-box ed-rectangle
    ed-instruction-box 32 erase
    ed-execution-active? if
        ed-source-box 16 + @ 1200 >= if
            ed-source-box 16 + @ 44 * 100 / to split
            split ed-source-text-box 16 + !
            ed-source-box @ split + 8 + ed-source-box 8 + @
            ed-source-box 16 + @ split - 8 - ed-source-box 24 + @ 26 -
            ed-instruction-box ed-rectangle
        else
            ed-source-box 24 + @ 34 - 45 * 100 / to split
            split ed-source-text-box 24 + !
            ed-source-box @ ed-source-box 8 + @ split + 8 +
            ed-source-box 16 + @ ed-source-box 24 + @ 34 - split -
            ed-instruction-box ed-rectangle
        then
    then ;

\ Split one visual row at a word boundary, hard-wrapping only an oversized word.
: ed-wrap-row ( a n cols -- shown consumed )
    {: a n cols | p col last c next :}
    0 to p 0 to col 0 to last cols 1 max to cols
    begin p n < while
        a p + c@ to c
        c 10 = if p p 1+ exit then
        c 13 = if col else c 9 = if col 4 + -4 and else col 1+ then then to next
        next cols > if
            c 32 = c 9 = or if
                p p 1+ to last
                begin last n < if a last + c@ dup 32 = swap 9 = or else 0 then while last 1+ to last repeat
                last n < if a last + c@ 10 = if last 1+ to last then then
                last exit
            then
            last if last last exit then
            p 0= if 1 1 else p p then exit
        then
        next to col p 1+ to p c 32 = c 9 = or if p to last then
    repeat p p ;

\ Grow the row index geometrically without imposing a transcript retention limit.
: ed-wrap-reserve ( -- )
    {: | capacity fresh :}
    ed-wrap-count @ ed-wrap-capacity @ < if exit then
    ed-wrap-capacity @ 2* 256 max to capacity
    capacity 16 * allocate throw to fresh
    ed-wrap-index @ if
        ed-wrap-index @ fresh ed-wrap-count @ 16 * move ed-wrap-index @ free throw
    then fresh ed-wrap-index ! capacity ed-wrap-capacity ! ;

\ Reflow on resize and incrementally index newly appended output.
: ed-wrap-update ( cols -- )
    {: cols | p shown used row :}
    cols 1 max to cols
    ed-wrap-cols @ cols = ed-wrap-length @ ed-log-length @ = and if exit then
    ed-wrap-cols @ cols <> ed-wrap-length @ ed-log-length @ > or if
        0 ed-wrap-count !
    then
    ed-log-start @ to p ed-wrap-count @ if
        -1 ed-wrap-count +! ed-wrap-index @ ed-wrap-count @ 16 * + @ to p
    then
    begin p ed-log-length @ < while
        ed-log @ p + ed-log-length @ p - cols ed-wrap-row to used to shown
        ed-wrap-reserve ed-wrap-index @ ed-wrap-count @ 16 * + to row
        p row ! shown row 8 + ! 1 ed-wrap-count +! p used + to p
    repeat cols ed-wrap-cols ! ed-log-length @ ed-wrap-length ! ;

\ Clear displayed output while preserving the session archive and replayable command records.
: ed-log-clear ( -- )
    ed-log-length @ ed-log-start ! 0 ed-log-scroll ! 0 ed-wrap-count ! -1 ed-wrap-length ! ;

