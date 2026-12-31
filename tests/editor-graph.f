\ Count source-reference mirror assertions without borrowing program stack values.
variable gm-checks

\ Fail with a numbered mirror regression diagnostic.
: gm-ok 1 gm-checks +! 0= if 0 to cli-writer s" FAILED mirror check " type gm-checks @ . cr 1 sys_exit, then ;

\ Allocate printable and binary bytes for memory previews and data links.
create gm-data 16 allot

\ A referenced word whose original version must remain linked after shadowing.
: gm-leaf gm-data drop ;

\ Retain the dictionary identity of the version compiled into the mirror root.
s" gm-leaf" dev-find constant gm-old-leaf

\ A token mentioned only in strings and comments must not become a word reference.
: gm-ignored ;

\ A quoted execution token is still an explicit dependency.
: gm-quoted ;

\ Exercise inline, quoted, assignment, and named storage references.
: gm-root
    {: gm-data | scratch :}
    gm-leaf gm-leaf ['] gm-leaf drop
    1 2 + drop ['] gm-quoted drop [char] gm-ignored drop
    s" gm-ignored gm-leaf" 2drop
    \ gm-ignored must not become a reference.
    gm-data to scratch ;

\ Shadow the callee after compiling the original root.
: gm-leaf 2drop ;

\ A word directly referring to storage must have a direct allocation link too.
: gm-storage gm-data drop ;

\ Recursion must be represented as a visible, walkable self edge.
: gm-recursive gm-recursive ;

\ A dependency beyond the visual wrap must remain attached to its exact source byte.
: gm-wrapped 0 drop 0 drop 0 drop 0 drop 0 drop 0 drop 0 drop 0 drop 0 drop gm-quoted ;

\ A branch-exclusive leaf must disappear with its only expanded parent.
: gm-branch-only ;

\ A shared leaf remains visible through a different expanded parent.
: gm-branch-shared ;

\ First branch exposes both exclusive and shared dependencies.
: gm-branch-a gm-branch-only gm-branch-shared ;

\ Second branch also exposes the shared dependency.
: gm-branch-b gm-branch-shared ;

\ Root keeps both branches reachable while either one is collapsed.
: gm-branch-root gm-branch-a gm-branch-b ;

\ Data pointer target used to check allocation branch collapse.
variable gm-branch-data

\ A named allocation that holds a pointer to another region.
variable gm-branch-pointer

\ Reference the pointer allocation directly from a compiled definition.
: gm-branch-data-root gm-branch-pointer drop ;

\ Find an existing mirror node without mutating the model under test.
: gm-node ( key kind -- index|-1 )
    {: key kind :} ed-graph-count @ 0 ?do
        ed-graph-nodes i 64 * + dup @ key = swap 8 + @ kind = and if i unloop exit then
    loop -1 ;

\ Test a directed edge between already located nodes.
: gm-edge? ( origin target -- flag )
    {: origin target :} ed-graph-edge-count @ 0 ?do
        ed-graph-edges i 16 * + dup @ origin = swap 8 + @ target = and if -1 unloop exit then
    loop 0 ;

\ Find an exact clickable source occurrence without resolving its name again.
: gm-link ( owner entry -- link|0 )
    {: owner entry | link :} ed-graph-link-count @ 0 ?do ed-graph-links i 32 * + to link
        link @ owner = link 8 + @ entry = and if link unloop exit then
    loop 0 ;

\ Ensure opened objects occupy independent free positions before manual dragging.
: gm-positions
    {: | left right different :} 0 to different
    ed-graph-count @ 0 ?do ed-graph-nodes i 64 * + to left
        left 32 + @ if 1 to different then
        i 0 ?do ed-graph-nodes i 64 * + to right
            left 24 + right 24 + ed-graph-overlap? 0= gm-ok
        loop
    loop different gm-ok ;

\ Verify full source, inline and quoted references, and expansion without replacing objects.
: gm-source-model
    {: | before count x y leaf data link col row info :} depth to before
    s" gm-root" dev-find ed-graph-build
    gm-old-leaf 0 gm-node dup 0< 0= gm-ok to leaf
    s" gm-leaf" dev-find 0 gm-node -1 = gm-ok
    s" +" dev-find 0 gm-node 0< 0= gm-ok
    s" gm-quoted" dev-find 0 gm-node 0< 0= gm-ok
    s" gm-ignored" dev-find 0 gm-node -1 = gm-ok
    s" gm-data" dev-find 0 gm-node -1 = gm-ok gm-data 1 gm-node -1 = gm-ok
    0 ed-graph-detail to info info @ 9 s" : gm-root" compare 0= gm-ok
    info 16 + @ 5 >= gm-ok ed-graph-nodes 48 + @ 160 >= gm-ok
    0 gm-old-leaf gm-link to link link 0<> gm-ok
    info @ link 16 + @ ed-graph-source-cell to row to col
    0 col row ed-graph-source-byte link 16 + @ = gm-ok
    ed-graph-nodes 24 + @ to x ed-graph-nodes 32 + @ to y ed-graph-count @ to count
    0 x 12 + col 10 * + y 0 ed-graph-content-offset + row 20 * + ed-graph-source-click
    ed-graph-selected @ leaf = gm-ok ed-graph-root @ gm-old-leaf = gm-ok
    ed-graph-count @ count > gm-ok
    ed-graph-nodes 24 + @ x = gm-ok ed-graph-nodes 32 + @ y = gm-ok
    gm-data 1 gm-node to data data 0< 0= gm-ok leaf data gm-edge? gm-ok
    s" gm-data" dev-find 0 gm-node -1 = gm-ok
    ed-graph-count @ to count ed-graph-back
    ed-graph-selected @ 0= gm-ok ed-graph-count @ count = gm-ok 0 leaf gm-edge? gm-ok
    gm-positions ed-graph-truncated @ 0= gm-ok depth before = gm-ok ;

\ Clicking a source word centers its definition or allocation in the actual canvas viewport.
: gm-follow-center ( width height owner entry -- )
    {: width height owner entry | link info node col row rect :} width height ed-layout
    owner entry gm-link to link link 0<> gm-ok owner ed-graph-detail to info
    info @ link 16 + @ ed-graph-source-cell to row to col ed-graph-nodes owner 64 * + to node
    owner node 24 + @ 12 + col 10 * + node 32 + @ owner ed-graph-content-offset + row 20 * + ed-graph-source-click
    ed-graph-focus-pending @ gm-ok ed-graph-focus
    ed-graph-selected @ ed-graph-rectangle to rect
    rect @ rect 16 + @ 2 / + ed-source-box @ ed-source-box 16 + @ 2 / + - abs 1 <= gm-ok
    rect 8 + @ rect 24 + @ 2 / +
    ed-source-box 8 + @ 24 + ed-mode-box 8 + @ + 2 / - abs 1 <= gm-ok
    ed-graph-focus-pending @ 0= gm-ok ;

\ Exercise centering in stacked and side-by-side workspaces for both node kinds.
: gm-focus-model
    {: | before leaf :} depth to before gm-old-leaf 0 gm-node to leaf
    1600 1100 0 gm-old-leaf gm-follow-center
    5120 1440 0 gm-old-leaf gm-follow-center
    1600 1100 leaf s" gm-data" dev-find gm-follow-center
    5120 1440 leaf s" gm-data" dev-find gm-follow-center
    depth before = gm-ok ;

\ Verify camera inverses, two-axis panning, pointer-anchored zoom, and movable objects.
: gm-camera-model
    {: | before x y wx wy count node :} depth to before 1600 1100 ed-layout
    1024 to ed-graph-zoom -120 ed-graph-camera-x ! 70 ed-graph-camera-y !
    -30 150 ed-graph-screen ed-graph-world 150 = gm-ok -30 = gm-ok
    35 -40 ed-graph-pan ed-graph-camera-x @ -155 = gm-ok ed-graph-camera-y @ 110 = gm-ok
    ed-source-box @ 200 + to x ed-source-box 8 + @ 150 + to y
    x y ed-graph-world to wy to wx x y 1 ed-graph-zoom-at
    x y ed-graph-world wy - abs 2 <= gm-ok wx - abs 2 <= gm-ok
    1024 to ed-graph-zoom ed-graph-nodes 24 + @ to x ed-graph-nodes 32 + @ to y
    ed-graph-count @ to count 0 45 -35 ed-graph-move
    ed-graph-nodes 24 + @ x 45 + = gm-ok ed-graph-nodes 32 + @ y 35 - = gm-ok
    ed-graph-count @ count = gm-ok
    0 gm-old-leaf 0 gm-node ed-graph-endpoints
    to wy to wx to y to x x wx + 2 / y wy + 2 / 0 gm-old-leaf 0 gm-node ed-graph-edge-hit? gm-ok
    ed-graph-fit ed-graph-zoom 0> gm-ok
    ed-graph-count @ 0 ?do i ed-graph-rectangle to node
        node @ ed-source-box @ >= gm-ok
        node 8 + @ ed-source-box 8 + @ 24 + >= gm-ok
        node @ node 16 + @ + ed-source-box @ ed-source-box 16 + @ + <= gm-ok
        node 8 + @ node 24 + @ + ed-mode-box 8 + @ <= gm-ok
    loop depth before = gm-ok ;

\ Allocation getters map to region objects, with stable refresh and source/graph toggles.
: gm-data-model
    {: | before count x y data :} depth to before
    s" gm-storage" dev-find ed-graph-build gm-data 1 gm-node to data data 0< 0= gm-ok
    s" gm-data" dev-find 0 gm-node -1 = gm-ok 0 data gm-edge? gm-ok
    ed-graph-nodes 24 + @ to x ed-graph-nodes 32 + @ to y ed-graph-count @ to count
    ed-graph-refresh ed-graph-count @ count = gm-ok
    ed-graph-nodes 24 + @ x = gm-ok ed-graph-nodes 32 + @ y = gm-ok 0 data gm-edge? gm-ok
    ed-system-source gm-old-leaf ed-graph-open ed-graph-text
    ed-cursor @ gm-old-leaf ed-execution-definition = gm-ok
    ed-graph-toggle ed-graph-root @ gm-old-leaf = gm-ok
    ed-graph-text s" gm-data" dev-find ed-graph-locate
    ed-graph-toggle ed-graph-root @ s" gm-data" dev-find = gm-ok
    ed-graph-nodes ed-graph-selected @ 64 * + 8 + @ 1 = gm-ok
    s" gm-root" dev-find ed-graph-build ed-system-source ed-graph-text
    ed-graph-active @ 0= gm-ok ed-entry @ s" gm-root" dev-find = gm-ok
    ed-graph-toggle ed-graph-root @ s" gm-root" dev-find = gm-ok
    1600 1100 ed-layout 0 ed-graph-active !
    ed-source-box @ 110 + ed-source-box 8 + @ 10 + 0 ed-debug-click gm-ok ed-graph-active @ gm-ok
    ed-source-box @ 10 + ed-source-box 8 + @ 10 + 0 ed-debug-click gm-ok ed-graph-active @ 0= gm-ok
    depth before = gm-ok ;

\ Verify recursive edge walking, title dragging, and the absence of invented call edges.
: gm-canvas-controls
    {: | before x y mx my index link info col row :} depth to before 1600 1100 ed-layout
    s" gm-recursive" dev-find ed-graph-build 0 0 gm-edge? gm-ok
    0 ed-graph-select ed-graph-focus
    0 0 ed-graph-endpoints to my to mx to y to x
    x mx + 2 / to mx y my + 2 / to my mx my 0 0 ed-graph-edge-hit? gm-ok
    mx my 0 ed-debug-click gm-ok ed-graph-selected @ 0= gm-ok
    ed-graph-focus ed-graph-nodes 24 + @ to x ed-graph-nodes 32 + @ to y
    x 24 + y 12 + ed-graph-screen to my to mx
    mx my 0 ed-debug-click gm-ok ed-graph-drag @ 2 = gm-ok
    mx 90 + my 40 + ed-graph-drag-update 0 ed-graph-drag !
    ed-graph-nodes 24 + @ x 90 + = gm-ok ed-graph-nodes 32 + @ y 40 + = gm-ok
    s" gm-storage" dev-find ed-graph-build
    s" gm-ignored" dev-find ed-graph-open s" gm-ignored" dev-find 0 gm-node to index
    index 0< 0= gm-ok 0 index gm-edge? 0= gm-ok
    s" gm-wrapped" dev-find ed-graph-build 0 s" gm-quoted" dev-find gm-link to link
    0 ed-graph-detail to info info @ link 16 + @ ed-graph-source-cell to row to col
    row 0> gm-ok 0 col row ed-graph-source-byte link 16 + @ = gm-ok
    ed-graph-nodes 24 + @ 12 + col 10 * + ed-graph-nodes 32 + @ 0 ed-graph-content-offset + row 20 * +
    0 -rot ed-graph-source-click ed-graph-root @ s" gm-quoted" dev-find = gm-ok
    58 ed-graph-key ed-mode @ 2 = gm-ok ed-focus @ 1 = gm-ok
    s" graph-fit" ed-line swap move 9 ed-line-length ! 9 ed-line-cursor ! ed-submit
    ed-mode @ 0= gm-ok ed-focus @ 0= gm-ok ed-graph-active @ gm-ok
    depth before = gm-ok ;

\ Locate a retained edge so visibility can be checked independently of its destination.
: gm-edge-record ( origin target -- edge|0 )
    {: origin target | edge :} ed-graph-edge-count @ 0 ?do ed-graph-edges i 16 * + to edge
        edge @ origin = edge 8 + @ target = and if edge unloop exit then
    loop 0 ;

\ Collapse hides exclusive descendants, preserves shared nodes, and restores saved positions.
: gm-collapse-model
    {: | before a b only shared count x y mx my :} depth to before
    s" gm-branch-root" dev-find ed-graph-build
    s" gm-branch-a" dev-find 0 gm-node to a s" gm-branch-b" dev-find 0 gm-node to b
    a ed-graph-grow b ed-graph-grow ed-graph-visibility
    s" gm-branch-only" dev-find 0 gm-node to only s" gm-branch-shared" dev-find 0 gm-node to shared
    only ed-graph-visible? gm-ok shared ed-graph-visible? gm-ok
    ed-graph-nodes only 64 * + dup 24 + @ to x 32 + @ to y ed-graph-count @ to count
    a ed-graph-branch-toggle a ed-graph-visible? gm-ok only ed-graph-visible? 0= gm-ok
    shared ed-graph-visible? gm-ok a shared gm-edge-record ed-graph-edge-visible? 0= gm-ok
    x 12 + y 12 + ed-graph-hit -1 = gm-ok
    ed-graph-refresh only ed-graph-visible? 0= gm-ok shared ed-graph-visible? gm-ok
    a ed-graph-branch-toggle only ed-graph-visible? gm-ok ed-graph-count @ count = gm-ok
    ed-graph-nodes only 64 * + dup 24 + @ x = gm-ok 32 + @ y = gm-ok
    s" gm-ignored" dev-find ed-graph-open
    1600 1100 ed-layout 0 ed-graph-select ed-graph-focus
    ed-graph-nodes 24 + @ 600 + ed-graph-nodes 32 + @ 12 + ed-graph-screen to my to mx
    mx my 0 ed-debug-click gm-ok a ed-graph-visible? 0= gm-ok b ed-graph-visible? 0= gm-ok
    shared ed-graph-visible? 0= gm-ok s" gm-ignored" dev-find 0 gm-node ed-graph-visible? gm-ok
    mx my 0 ed-debug-click gm-ok a ed-graph-visible? gm-ok only ed-graph-visible? gm-ok
    256 to ed-graph-zoom
    ed-graph-nodes 24 + @ 604 + ed-graph-nodes 32 + @ 12 + ed-graph-screen to my to mx
    mx my 0 ed-debug-click gm-ok a ed-graph-visible? 0= gm-ok
    mx my 0 ed-debug-click gm-ok a ed-graph-visible? gm-ok
    depth before = gm-ok ;

\ Other preparations must not reopen a collapsed allocation's pointer relationships.
: gm-collapse-data-model
    {: | before pointer target :} depth to before gm-branch-data gm-branch-pointer !
    s" gm-branch-data-root" dev-find ed-graph-build
    gm-branch-pointer 1 gm-node to pointer gm-branch-data 1 gm-node to target
    target ed-graph-visible? gm-ok pointer ed-graph-branch-toggle target ed-graph-visible? 0= gm-ok
    ed-graph-prepare ed-graph-visibility target ed-graph-visible? 0= gm-ok
    pointer ed-graph-branch-toggle target ed-graph-visible? gm-ok
    0 gm-branch-pointer ! depth before = gm-ok ;

\ Keep symbolic memory addresses and the ASCII preview in their established columns.
: gm-ascii-model
    {: | before writer :} depth to before
    s" Hello!" gm-data swap move 0 gm-data 6 + c! 255 gm-data 7 + c!
    cli-writer to writer ed-panel ed-format gm-data 8 ed-memory-ascii
    ed-formatted s" Hello!.." compare 0= gm-ok writer to cli-writer
    ed-panel ed-format gm-data 8 ed-memory-cell-text
    ed-formatted drop 1+ 3 s" gm-" compare 0= gm-ok
    ed-panel ed-sink-length @ + 8 - 8 s" Hello!.." compare 0= gm-ok writer to cli-writer
    depth before = gm-ok ;

\ A name occurring only in documentation must not become a dependency.
: gm-doc-mentioned ;

\ First documentation line names gm-doc-mentioned.
\ 01234567890123456789012345678901234567890123456789012345678901234567890123456789
\
    \ An indented documentation line.
: gm-doc-root gm-quoted ;

\ Original documentation belongs to the original retained definition.
: gm-doc-version gm-quoted ;

\ Keep the original entry after a later definition shadows the same spelling.
s" gm-doc-version" dev-find constant gm-doc-original

\ Replacement documentation belongs only to the new retained definition.
: gm-doc-version gm-ignored ;

\ Named allocation documentation appears above the live memory rows.
create gm-doc-region 256 allot

\ Reserve an unnamed region that must not borrow a nearby allocation's comments.
here constant gm-doc-anonymous

\ Keep the unnamed region large enough for a live graph data object.
32 allot

\ Click a documentation disclosure through the same world/screen mapping as the UI.
: gm-doc-click ( index -- )
    64 * ed-graph-nodes + dup 24 + @ 40 + swap 32 + @ 42 +
    ed-graph-screen 0 ed-debug-click gm-ok ;

\ Verify exact preceding spans, clean wrapping, disclosure geometry, and live source links.
: gm-doc-model
    {: | before record a n next node height x y count links edges :} depth to before
    1600 1100 ed-layout s" gm-doc-root" dev-find ed-graph-build ed-graph-focus
    0 ed-graph-documentation to record record @ 0<> gm-ok
    record @ record 8 + @ ed-graph-doc-line to next to n to a
    a n s" First documentation line names gm-doc-mentioned." compare 0= gm-ok
    record 16 + @ 5 = gm-ok 0 ed-graph-doc-open? 0= gm-ok
    0 ed-graph-doc-height 24 = gm-ok 0 ed-graph-content-offset 58 = gm-ok
    s" gm-doc-mentioned" dev-find 0 gm-node -1 = gm-ok
    ed-graph-nodes to node node 48 + @ to height node 24 + @ to x node 32 + @ to y
    ed-graph-count @ to count ed-graph-link-count @ to links ed-graph-edge-count @ to edges
    0 gm-doc-click 0 ed-graph-doc-open? gm-ok
    0 ed-graph-doc-height 132 = gm-ok node 48 + @ height 108 + = gm-ok
    node 24 + @ x = gm-ok node 32 + @ y = gm-ok
    ed-graph-count @ count = gm-ok ed-graph-link-count @ links = gm-ok ed-graph-edge-count @ edges = gm-ok
    0 x 40 + y 62 + ed-graph-source-click ed-graph-selected @ 0= gm-ok
    1600 1100 0 s" gm-quoted" dev-find gm-follow-center
    0 ed-graph-doc-open? gm-ok ed-graph-selected @ ed-graph-doc-open? 0= gm-ok
    ed-graph-back ed-graph-refresh 0 ed-graph-doc-open? gm-ok node 48 + @ height 108 + = gm-ok
    0 ed-graph-branch-toggle 0 ed-graph-doc-open? gm-ok ed-graph-refresh
    0 ed-graph-doc-open? gm-ok node 56 + @ 1 and 0= gm-ok 0 ed-graph-branch-toggle
    ed-graph-focus 0 gm-doc-click 0 ed-graph-doc-open? 0= gm-ok node 48 + @ height = gm-ok
    256 to ed-graph-zoom 0 gm-doc-click 0 ed-graph-doc-open? gm-ok
    0 gm-doc-click 0 ed-graph-doc-open? 0= gm-ok
    depth before = gm-ok ;

\ Historical definitions keep their own documentation even after same-name shadowing.
: gm-doc-versions
    {: | before record :} depth to before gm-doc-original ed-graph-build
    0 ed-graph-documentation to record
    record @ record 8 + @ ed-graph-doc-line drop
    s" Original documentation belongs to the original retained definition." compare 0= gm-ok
    s" gm-doc-version" dev-find ed-graph-build 0 ed-graph-documentation to record
    record @ record 8 + @ ed-graph-doc-line drop
    s" Replacement documentation belongs only to the new retained definition." compare 0= gm-ok
    depth before = gm-ok ;

\ Documentation moves memory hit targets by exactly the same height as rendered rows.
: gm-doc-data
    {: | before record node height :} depth to before
    1600 1100 ed-layout s" gm-doc-region" dev-find ed-graph-build ed-graph-focus
    ed-graph-nodes to node node 8 + @ 1 = gm-ok 0 ed-graph-documentation to record
    record @ record 8 + @ ed-graph-doc-line drop
    s" Named allocation documentation appears above the live memory rows." compare 0= gm-ok
    node 48 + @ to height 0 gm-doc-click 0 ed-graph-doc-open? gm-ok node 48 + @ height > gm-ok
    gm-doc-region ed-watch-at -1 = gm-ok
    0 node 24 + @ 220 + node 32 + @ 0 ed-graph-content-offset + 228 + ed-graph-data-click
    gm-doc-region ed-watch-at 0< 0= gm-ok
    0 node 24 + @ 220 + node 32 + @ 0 ed-graph-content-offset + 228 + ed-graph-data-click
    gm-doc-region ed-watch-at -1 = gm-ok
    0 gm-doc-click node 48 + @ height = gm-ok
    gm-doc-anonymous ed-graph-data ed-graph-prepare ed-graph-documentation @ 0= gm-ok
    depth before = gm-ok ;

\ Official library documentation must be attached to the packaged salon definition.
: gm-doc-official
    {: | before record :} depth to before
    s" salon" dev-find ed-graph-build 0 ed-graph-documentation to record
    record @ 0<> gm-ok record 16 + @ 0> gm-ok
    record @ record 8 + @ ed-graph-doc-line drop
    s" Compile and play a directory. Dwell stays at 8 seconds unless already set." compare 0= gm-ok
    0 ed-graph-doc-toggle 0 ed-graph-doc-open? gm-ok
    depth before = gm-ok ;

['] ed-output to cli-writer gm-source-model gm-focus-model gm-camera-model gm-data-model gm-canvas-controls
gm-collapse-model gm-collapse-data-model gm-ascii-model gm-doc-model gm-doc-versions gm-doc-data gm-doc-official 0 to cli-writer

s" word mirrors passed" type cr bye
