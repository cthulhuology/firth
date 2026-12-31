\ Text atlas and the native multi-panel editor window.

\ Raylib texture for the Shady ASCII atlas.
create ed-texture 24 allot

\ Sixteen by six 10x20 glyph cells, white RGB and Slug alpha.
create ed-atlas 76800 allot

\ Raylib RGBA image descriptor.
create ed-image 24 allot

\ Source rectangle for one atlas glyph.
create ed-source-rect 16 allot

\ Destination of one glyph.
create ed-dest-point 8 allot

\ True after an authorized quit command.
variable ed-quitting

\ Frames rendered by the current window.
variable ed-frames

\ Current window width.
variable ed-width

\ Current window height.
variable ed-height

\ Height of the source and execution panels.
variable ed-main-height

\ Beginning of the execution panel columns.
variable ed-side-x

\ First token of the current editor command.
variable ed-command-a

\ Length of the editor command token.
variable ed-command-n

\ Remaining command argument bytes.
variable ed-args-a

\ Remaining command argument count.
variable ed-args-n

\ Input file selected before the editor borrowed the native reader.
variable ed-original-input

\ Rasterize one printable ASCII glyph using Shady's analytic quadratic coverage.
: ed-atlas-glyph ( c -- )
    {: | c pixel alpha :}
    to c c char->gid slug-build 17e ppex f! 17e ppey f!
    20 0 do 10 0 do
        i s>f 0.5e f+ 17e f/ 15.5e j s>f f- 17e f/ banded-coverage
        0e fmax 1e fmin 255e f* f>s to alpha
        c 32 - 16 mod 10 * i + c 32 - 16 / 20 * j + 160 * + 4 * ed-atlas + to pixel
        255 pixel c! 255 pixel 1+ c! 255 pixel 2 + c! alpha pixel 3 + c!
    loop loop ;

\ Build a reusable text atlas from a fixed-width TrueType font, with no RDNA requirement.
: ed-font ( a n -- )
    load-font ed-atlas 76800 erase
    127 32 do i ed-atlas-glyph loop
    ed-atlas ed-image ! 160 ed-image 8 + l! 120 ed-image 12 + l!
    1 ed-image 16 + l! 7 ed-image 20 + l!
    ed-texture ed-image LoadTextureFromImage drop drop-font ;

\ Preserve size, position, and maximization while recreating a window around fork.
create ed-fork-window-state 32 allot

\ Preserve all eight application floating registers during window restoration.
create ed-fork-window-floating 112 allot

\ Address the isolated floating workspace from native wrappers.
ed-fork-window-floating 'DATA @d - constant ed-fork-window-float-offset

\ Close the graphics connection so no live DRM or X11 window is inherited by fork.
: (ed-fork-window-release) ( -- )
    GetScreenWidth ed-fork-window-state ! GetScreenHeight ed-fork-window-state 8 + !
    ed-fork-window-state 16 + GetWindowPosition drop
    IsWindowMaximized ed-fork-window-state 24 + !
    ed-texture UnloadTexture ed-texture 24 erase CloseWindow ;

\ Release graphics without borrowing the application's floating stack.
def ed-fork-window-release
    rcx 'DATA [r13] mov, rcx ed-fork-window-float-offset #add, 0 [rcx] fnsave,
    offset (ed-fork-window-release) #call,
    rcx 'DATA [r13] mov, rcx ed-fork-window-float-offset #add, 0 [rcx] frstor, ret,

\ Reopen a parent-owned graphics connection and upload the retained CPU font atlas.
: (ed-fork-window-restore) ( -- )
    4 SetTraceLogLevel 4 SetConfigFlags
    ed-fork-window-state @ ed-fork-window-state 8 + @ s" Firth - editor and debugger" >path InitWindow
    IsWindowReady 0= s" cannot restore editor window after fork" ?err
    1400 1000 SetWindowMinSize 0 SetExitKey 30 SetTargetFPS
    ed-fork-window-state 16 + sf@ f>s ed-fork-window-state 20 + sf@ f>s SetWindowPosition
    ed-texture ed-image LoadTextureFromImage drop
    ed-fork-window-state 24 + @ if MaximizeWindow then ;

\ Catch restoration errors before reinstating the application's floating environment.
: ed-fork-window-start ( -- error ) ['] (ed-fork-window-restore) catch ;

\ Restore graphics and the caller's complete floating stack before reporting errors.
def ed-fork-window-restore
    rcx 'DATA [r13] mov, rcx ed-fork-window-float-offset #add, 0 [rcx] fnsave,
    offset ed-fork-window-start #call,
    rcx 'DATA [r13] mov, rcx ed-fork-window-float-offset #add, 0 [rcx] frstor,
    offset throw #jmp,

\ Draw bounded text with newline and tab handling through the Shady atlas.
: ed-draw-text ( a n x y cols rows color -- )
    {: | a n x y cols rows color col row c :}
    to color to rows to cols to y to x to n to a
    0 to col 0 to row
    n 0 ?do a i + c@ to c
        c 10 = if 0 to col row 1+ to row else
            c 9 = if col 4 + -4 and to col else
                c 13 <> if
                    col ed-text-left @ >= col ed-text-left @ - cols < and row rows < and if
                        c 32 < c 126 > or if 63 to c then
                        c 32 - 16 mod 10 * s>f ed-source-rect sf!
                        c 32 - 16 / 20 * s>f ed-source-rect 4 + sf!
                        10e ed-source-rect 8 + sf! 20e ed-source-rect 12 + sf!
                        x col ed-text-left @ - 10 * + s>f ed-dest-point sf! y row 20 * + s>f ed-dest-point 4 + sf!
                        ed-texture ed-source-rect ed-dest-point color DrawTextureRec
                    then col 1+ to col
                then
            then
        then row rows >= if unloop exit then
    loop ;

\ Draw one labelled panel and return its interior origin and text dimensions.
: ed-box ( a n x y w h -- x' y' cols rows )
    {: | a n x y w h :}
    to h to w to y to x to n to a
    x y w h $ff29221d DrawRectangle
    x y w 24 $ff42352b DrawRectangle
    a n x 8 + y 2 + w 16 - 10 / 1 $ffefc998 ed-draw-text
    x 8 + y 28 + w 16 - 10 / h 32 - 20 / 0 max ;

\ Draw the current source with a line-number gutter and a visible insertion cursor.
: ed-source-view ( -- )
    {: | x y cols rows p line ccol crow finish :}
    s" [SOURCE]  GRAPH" ed-source-text-box ed-rectangle@ ed-box
    to rows to cols to y to x ed-source-text-box 24 + @ 32 - 20 / 0 max to rows
    0 to ccol ed-cursor @ ed-cursor @ ed-bol ?do
        ed-buffer i + c@ 9 = if ccol 4 + -4 and to ccol else ccol 1+ to ccol then
    loop
    ccol ed-source-left @ < if ccol ed-source-left ! then
    ccol ed-source-left @ - cols 10 - >= if ccol cols 11 - - 0 max ed-source-left ! then
    ed-cursor @ ed-top @ < if ed-cursor @ ed-bol ed-top ! then
    ed-top @ to p 0 to crow
    begin crow rows < p ed-cursor @ ed-eol < and p ed-length @ < and while
        p ed-eol 1+ to p crow 1+ to crow
    repeat
    crow rows >= if
        ed-cursor @ ed-bol to p rows 2 - 0 max 0 ?do p 0> if p 1- ed-bol to p then loop p ed-top !
    then
    1 to line ed-top @ 0 ?do ed-buffer i + c@ 10 = if line 1+ to line then loop
    ed-top @ to p
    rows 0 ?do
        p ed-break-line ?dup if
            dup 16 + @ if s" *" else s" o" then
            x y i 20 * + 2 1 $ff9696ff ed-draw-text drop
        then
        ed-panel ed-format line . ed-formatted x 20 + y i 20 * + 6 1 $ff8f918d ed-draw-text
        p ed-eol to finish
ed-execution-source-valid? if
            ed-execution-source @ p >= ed-execution-source @ finish < and if
                0 to ccol ed-execution-source @ p ?do
                    ed-buffer i + c@ 9 = if ccol 4 + -4 and to ccol else ccol 1+ to ccol then
                loop ccol ed-source-left @ - to ccol
                ccol 0< 0= ccol cols 9 - < and if
                    x 90 + ccol 10 * + y i 20 * +
                    ed-execution-length @ cols 9 - ccol - min 10 * 19 $ff655239 DrawRectangle
                    s" >" x 10 + y i 20 * + 1 1 $ff88ddff ed-draw-text
                then
            then
        then
        ed-source-left @ ed-text-left !
        ed-buffer p + finish p - x 90 + y i 20 * + cols 9 - 1 $ffebe3d9 ed-draw-text
        0 ed-text-left !
        ed-cursor @ p >= ed-cursor @ finish <= and if
            0 to ccol ed-cursor @ p ?do
                ed-buffer i + c@ 9 = if ccol 4 + -4 and to ccol else ccol 1+ to ccol then
            loop
            ccol ed-source-left @ - to ccol ccol 0 >= ccol cols 9 - < and if
                x 90 + ccol 10 * + y i 20 * + ed-reference-width cols 9 - ccol - min 10 * 19 ed-mode @ 1 = if $778de0b1 else $7799c9ef then DrawRectangle
            then
        then
        finish ed-length @ >= if unloop exit then
        finish 1+ to p line 1+ to line
    loop ;

\ Display see's complete native instruction text and an independent current-PC row.
: ed-instruction-view ( -- )
    {: | x y cols rows first row index :}
    ed-panel ed-format s" SEE " type ed-execution-entry @ ?dup if .name else
        ed-execution-pc @ 'SCRATCH @d >= ed-execution-pc @ 'SCRATCH @d 4096 + < and if
            s" [scratch]" else s" [outside Firth code]" then type
    then
    s"   > RIP / next instruction   wheel scroll; Shift: horizontal" type
    ed-formatted ed-instruction-box ed-rectangle@ ed-box to rows to cols to y to x
    ed-instruction-top @ ed-instruction-count @ rows - 0 max min 0 max to first
    first ed-instruction-top !
    rows 0 ?do first i + to index index ed-instruction-count @ < if
        ed-instructions @ index 544 * + to row
        index ed-instruction-current @ = if
            x y i 20 * + cols 10 * 19 $ff655239 DrawRectangle
            s" >" x y i 20 * + 1 1 $ff88ddff ed-draw-text
        then
        ed-instruction-left @ ed-text-left !
        row cols 110 < ed-instruction-text x 20 + y i 20 * + cols 2 - 1 $ffebe3d9 ed-draw-text
        0 ed-text-left !
    then loop ;

\ Print occupied x87 entries as exact ten-byte hexadecimal register values.
: ed-float-view ( -- )
    {: | fp phys :}
    s" 80-bit hex, ST0 first" type cr
    trapped? if
        debug-state @ 224 + @ to fp
        fp if 8 0 do fp 2 + w@ 11 rshift 7 and i + 7 and 1 swap lshift fp 4 + c@ and if
            i . 10 0 do fp 32 + j 16 * + 9 i - + c@ 2 .hex loop cr
        then loop then
    else
        8 0 do ed-floating 4 + w@ 11 rshift 7 and i + 7 and to phys
            ed-floating 8 + w@ phys 2* rshift 3 and 3 <> if
                i . 10 0 do ed-floating 28 + j 10 * + 9 i - + c@ 2 .hex loop cr
            then
        loop
    then ;

\ Draw one compact inspector using a preserved-context formatter.
: ed-inspector ( rect title-a title-n formatter color -- )
    {: rect a n formatter color | x y cols rows :}
    a n rect ed-rectangle@ ed-box to rows to cols to y to x
    rows ed-stack-rows ! ed-panel ed-format formatter execute
    ed-formatted x y cols rows color ed-draw-text ;

\ Keep each of the three stacks separately labelled and aligned like the registers.
: ed-stacks-panel ( -- )
    ed-data-box s" DATA STACK" ['] ed-data-view $ffebe3d9 ed-inspector
    ed-return-box s" RETURN / CALL STACK" ['] ed-return-view $ffebe3d9 ed-inspector
    ed-float-box s" FLOAT STACK" ['] ed-float-view $ffebe3d9 ed-inspector ;

\ Draw registers in a narrow panel sized to their seventeen actual rows.
: ed-register-panel ( -- )
    ed-register-box s" REGISTERS" ['] ed-register-view $ffb6d5ef ed-inspector ;

\ Skip physical text rows without reading past a counted span.
: ed-skip-rows ( a n rows -- a' n' )
    {: a n rows | p :} 0 to p
    begin rows 0> p n < and while
        a p + c@ 10 = if rows 1- to rows then p 1+ to p
    repeat a p + n p - ;


\ Row-to-control map for the breakpoint/watch sidebar.
create ed-debug-rows 2048 allot

\ Number of text rows in the mapped debugger list.
variable ed-debug-row-count

\ Register the next printed inspector row as a clickable control.
: ed-debug-row ( record kind -- )
    {: record kind | row :} ed-debug-row-count @ 128 >= if exit then
    ed-debug-rows ed-debug-row-count @ 16 * + to row record row ! kind row 8 + !
    1 ed-debug-row-count +! ;

\ Print a watch mode consistently in the memory and breakpoint browsers.
: ed-watch-mode-text ( index -- )
    64 * ed-watch-access + @ case
        2 of s" READ" endof 4 of s" WRITE" endof 6 of s" R/W" endof
        s" CHANGE" rot endcase type ;

\ Read a watch's current bytes on each repaint without changing its detection snapshot.
: ed-watch-current-text ( slot -- )
    {: slot | address bytes value :} slot @ to address slot 8 + @ to bytes
    s"     now: " type address bytes ed-data? 0= if s" unavailable" type exit then
    bytes cell <= if
        0 to value bytes 0 ?do address i + c@ i 8 * lshift value or to value loop
        bytes cell = if value . else value unsigned-text type then
    else bytes unsigned-text type s"  bytes" type then ;

\ Show up to eight live bytes and their printable ASCII independently of watch mode.
: ed-watch-preview-text ( slot -- )
    {: slot | address bytes c :} slot @ to address slot 8 + @ to bytes s"     " type
    address bytes ed-data? 0= if s" [outside allocated data]" type exit then
    bytes 8 min to bytes bytes 0 ?do address i + c@ 2 .hex loop
    8 bytes - 2* spaces s"  |" type bytes 0 ?do address i + c@ to c
        c 32 >= c 126 <= and if c else 46 then emit
    loop 124 emit slot 8 + @ bytes > if s" ..." type then ;

\ Format retained breakpoint markers and individually switchable watches.
: ed-debug-controls ( -- )
    {: | record slot meta :} 0 ed-debug-row-count !
    0 0 ed-debug-row s" Click: on/off; right: clear" type cr
    16 0 do ed-breakpoints i 48 * + to record record @ if
        record 1 ed-debug-row
        record 16 + @ if s" [*] " else s" [ ] " then type record @ .name cr
    then loop
    0 0 ed-debug-row s" WATCHES  on/off; right clears" type cr
    16 0 do ed-watches i 288 * + to slot slot @ if
        i 2 ed-debug-row slot 16 + @ if s" [*] " else s" [ ] " then type
        i . slot @ ed-data-owner ?dup if .name else slot @ 'DATA @d - 8 .hex then space i ed-watch-mode-text
        ed-watch-hit @ i 1+ = if s" HIT" type then cr
        0 0 ed-debug-row slot ed-watch-current-text cr
        0 0 ed-debug-row slot ed-watch-preview-text cr
        0 0 ed-debug-row ed-watch-access i 64 * + to meta
        s"    R:" type meta 8 + @ . s" W:" type meta 16 + @ . s" n:" type slot 8 + @ . cr
    then loop ;

\ Display the separate data dictionary with names, allocation extents, and flags.
: ed-data-list-view ( -- )
    {: | x y cols rows record index :}
    s" DATA WORDS [MEMORY]  :data-words filter" ed-memory-box ed-rectangle@ ed-box
    to rows to cols to y to x ed-data-refresh
    ed-data-list-top @ ed-data-match-count rows 2 / - 0 max min ed-data-list-top !
    rows 2 / 0 ?do ed-data-list-top @ i + to index index ed-data-list-entry to record
        record if
            ed-panel ed-format record @ .name
            ed-formatted x y i 40 * + cols 1 $ffebe3d9 ed-draw-text
            ed-panel ed-format s" +" type record 8 + @ 8 .hex space
            record 24 + @ 1 and 0= if 126 emit then record 16 + @ . s" bytes " type
            record 24 + @ 2 and if s" V" else s" saved" then type
            ed-formatted x y i 40 * + 20 + cols 1 $ffb1dfbd ed-draw-text
        then
    loop ;

\ Render printable bytes literally and replace other bytes with dots.
: ed-memory-ascii ( address bytes -- )
    {: address bytes | c :} bytes 0 ?do address i + c@ to c
        c 32 >= c 126 <= and if c else 46 then emit
    loop ;

\ Fit the allocation name and offset in the address column, retaining the full name below.
: ed-memory-label ( address width -- )
    {: address width | record name length offset digits room :}
    address ed-data-region to record record if
        record @ dup 16 + @ source-origin + to name 8 + @ to length
        address record 8 + @ >dfa - unsigned-text to digits to offset
        width digits - 1- 0 max to room
        length room > if name room 1- 0 max type room if 126 emit then else
            name length type
        then 43 emit offset digits type length room < if room length - spaces then
    else address 'DATA @d - width 8 min .hex width 8 - 0 max spaces then ;

\ Put symbolic addresses on the left and an eight-byte ASCII preview on the right.
: ed-memory-cell-text ( address bytes -- )
    {: address bytes | marked width :}
    ed-memory-box 16 + @ 16 - 10 / 29 - 6 max to width
    address ed-watch-at dup 0< if drop s" ." else
        288 * ed-watches + 16 + @ if s" *" else s" -" then
    then type address width ed-memory-label space
    bytes cell = if address @ 16 .hex else
        bytes 0 ?do address i + c@ 2 .hex loop 8 bytes - 2* spaces
    then space
    0 to marked bytes 0 ?do address i + ed-volatile? if marked 1+ to marked then loop
    marked bytes = if 86 else marked if 118 else 46 then then emit space
    address bytes ed-memory-ascii ;

\ Draw selectable cell rows with watch markers, volatility, and pointer controls.
: ed-memory-panel ( -- )
    {: | x y cols rows a n index meta selected :}
    ed-data-list-active @ if ed-data-list-view exit then
    s" DATA  [<] [PTR] [MODE] [GRAPH] [WORDS]" ed-memory-box ed-rectangle@ ed-box
    to rows to cols to y to x
    ed-memory @ 'DATA @d max 'DATA @d >DATA @d + 1- min ed-memory !
    ed-memory-selected @ 1 ed-data? 0= if ed-memory @ ed-memory-selected ! then
    s" W name+offset / hex / V / ASCII" x y cols 1 $ff8f918d ed-draw-text
    8 0 do ed-memory @ i cells + to a 'DATA @d >DATA @d + a - cell min 0 max to n
        n if
            a ed-memory-selected @ = if x y i 1+ 20 * + cols 10 * 19 $ff433d2d DrawRectangle then
            ed-panel ed-format a n ed-memory-cell-text
            ed-formatted x y i 1+ 20 * + cols 1 $ffb1dfbd ed-draw-text
        then
    loop
    ed-memory-selected @ to selected selected ed-watch-at to index
    ed-panel ed-format
    selected ed-data-region ?dup if
        dup @ .name dup 8 + @ >dfa selected swap - dup if 43 emit . else drop then
        s" /" type dup 24 + @ 1 and 0= if 126 emit then 16 + @ .
    else s" [unassigned data]" type then
    s"  @+" type selected 'DATA @d - 8 .hex space 8 0 do selected i + 1 ed-data? if
        selected i + ed-volatile? if 86 else 46 then emit
    then loop
    selected cell ed-data? if selected @ 1 ed-data? if s"  -> +" type selected @ 'DATA @d - 8 .hex then then cr
    index 0< if s" Gutter: watch; right click: pointer" type cr else
        index ed-watch-mode-text s"  " type ed-watch-access index 64 * + to meta
        s" R:" type meta 8 + @ . s" W:" type meta 16 + @ . cr
        meta 24 + @ if
            s" last " type meta 24 + @ 16 .hex cr meta 24 + @ ed-symbol cr
            s" data +" type meta 32 + @ 'DATA @d - 8 .hex cr
        then
    then
    ed-formatted x y 180 + cols rows 9 - 0 max $ffefc998 ed-draw-text ;

\ Viewport rectangle reused for one object's transformed bounds.
create ed-graph-screen-rect 32 allot

\ Scaled destination rectangle for atlas glyphs.
create ed-graph-glyph-rect 16 allot

\ Zero rotation origin for scaled atlas glyphs.
create ed-graph-glyph-origin 8 allot

\ Canvas drag state: zero idle, one background, two node title.
variable ed-graph-drag

\ Last mouse x while dragging in the spatial workspace.
variable ed-graph-drag-x

\ Last mouse y while dragging in the spatial workspace.
variable ed-graph-drag-y

\ Node moved by a title drag.
variable ed-graph-drag-node

\ Scale world distances without borrowing the user's floating stack.
: ed-graph-scale ( distance -- pixels ) ed-graph-zoom * 1024 / ;

\ Transform a canvas position to screen coordinates inside the source workspace.
: ed-graph-screen ( x y -- sx sy )
    {: x y :} x ed-graph-camera-x @ - ed-graph-scale ed-source-box @ 8 + +
    y ed-graph-camera-y @ - ed-graph-scale ed-source-box 8 + @ 32 + + ;

\ Invert the camera transform for source links, edges, and object dragging.
: ed-graph-world ( sx sy -- x y )
    {: sx sy :} sx ed-source-box @ 8 + - 1024 * ed-graph-zoom / ed-graph-camera-x @ +
    sy ed-source-box 8 + @ 32 + - 1024 * ed-graph-zoom / ed-graph-camera-y @ + ;

\ Convert an object's persistent world rectangle to the current viewport.
: ed-graph-rectangle ( index -- rectangle )
    {: index | node :} ed-graph-nodes index 64 * + to node
    node 24 + @ node 32 + @ ed-graph-screen ed-graph-screen-rect 8 + ! ed-graph-screen-rect !
    node 40 + @ ed-graph-scale 1 max ed-graph-screen-rect 16 + !
    node 48 + @ ed-graph-scale 1 max ed-graph-screen-rect 24 + ! ed-graph-screen-rect ;

\ Fit all opened objects, including branches on either side of the initial definition.
: ed-graph-fit ( -- )
    {: | left top right bottom node width height :}
    ed-graph-count @ 0= if exit then
    ed-graph-nodes 24 + @ to left ed-graph-nodes 32 + @ to top
    left to right top to bottom
    ed-graph-count @ 0 ?do i ed-graph-visible? if ed-graph-nodes i 64 * + to node
        left node 24 + @ min to left top node 32 + @ min to top
        right node 24 + @ node 40 + @ + max to right
        bottom node 32 + @ node 48 + @ + max to bottom
    then loop ed-source-box 16 + @ 32 - to width ed-source-box 24 + @ 76 - to height
    width 1024 * right left - 80 + / height 1024 * bottom top - 80 + / min
    16 max 1024 min to ed-graph-zoom
    left right left - 2 / + width 1024 * ed-graph-zoom / 2 / - ed-graph-camera-x !
    top bottom top - 2 / + height 1024 * ed-graph-zoom / 2 / - ed-graph-camera-y !
    0 ed-graph-fit-pending ! 0 ed-graph-focus-pending ! ;

\ Center the selected object in the canvas at readable size.
: ed-graph-focus ( -- )
    {: | node :} ed-graph-nodes ed-graph-selected @ 64 * + to node
    1024 to ed-graph-zoom
    node 24 + @ node 40 + @ 2 / + ed-source-box 16 + @ 16 - 2 / - ed-graph-camera-x !
    node 32 + @ node 48 + @ 2 / +
    ed-mode-box 8 + @ ed-source-box 8 + @ - 24 - 2 / 8 - - ed-graph-camera-y !
    0 ed-graph-focus-pending ! ;

\ Zoom around the mouse so its world position stays stationary.
: ed-graph-zoom-at ( mx my direction -- )
    {: mx my direction | x y :} mx my ed-graph-world to y to x
    direction 0> if ed-graph-zoom 5 * 4 / else ed-graph-zoom 4 * 5 / then
    16 max 2048 min to ed-graph-zoom
    x mx ed-source-box @ 8 + - 1024 * ed-graph-zoom / - ed-graph-camera-x !
    y my ed-source-box 8 + @ 32 + - 1024 * ed-graph-zoom / - ed-graph-camera-y ! ;

\ Pan freely in both dimensions, including negative world coordinates.
: ed-graph-pan ( dx dy -- )
    {: dx dy :} dx 1024 * ed-graph-zoom / negate ed-graph-camera-x +!
    dy 1024 * ed-graph-zoom / negate ed-graph-camera-y +! ;

\ Move a node in world space while retaining all of its connected edges.
: ed-graph-move ( index dx dy -- )
    {: index dx dy | node :} ed-graph-nodes index 64 * + to node
    dx 1024 * ed-graph-zoom / node 24 + +! dy 1024 * ed-graph-zoom / node 32 + +! ;

\ Start a background or object drag at the current pointer location.
: ed-graph-drag-start ( mx my kind index -- )
    ed-graph-drag-node ! ed-graph-drag ! ed-graph-drag-y ! ed-graph-drag-x ! ;

\ Keep a drag active beyond the viewport until its mouse button is released.
: ed-graph-drag-update ( mx my -- )
    {: mx my | dx dy :} mx ed-graph-drag-x @ - to dx my ed-graph-drag-y @ - to dy
    ed-graph-drag @ 2 = if ed-graph-drag-node @ dx dy ed-graph-move else dx dy ed-graph-pan then
    mx ed-graph-drag-x ! my ed-graph-drag-y ! ;

\ Find the source dependency containing one actual byte, excluding comments and locals.
: ed-graph-source-link ( index byte -- entry|0 )
    {: index byte | link :} ed-graph-link-count @ 0 ?do ed-graph-links i 32 * + to link
        link @ index = if byte link 16 + @ >= byte link 16 + @ link 24 + @ + < and if
            link 8 + @ unloop exit
        then then
    loop 0 ;

\ Map a wrapped source cell back to its retained source byte.
: ed-graph-source-byte ( index column row -- byte|0 )
    {: index column row | info p finish col line c next :}
    index ed-graph-detail to info info @ to p info 8 + @ to finish 0 to col 0 to line
    begin p finish < while
        p c@ to c c 10 = if 0 to col line 1+ to line else
            c 13 <> if c 9 = if col 4 + -4 and else col 1+ then to next
                line row = column col >= and column next < and if p exit then
                next to col col 60 >= if col 60 / line + to line col 60 mod to col then
            then
        then p 1+ to p line row > if 0 exit then
    repeat 0 ;

\ Draw one scaled atlas glyph in world coordinates, culling outside the source viewport.
: ed-graph-glyph ( c x y color -- )
    {: c x y color | sx sy :} ed-graph-zoom 128 < if exit then
    x y ed-graph-screen to sy to sx
    sx ed-source-box @ 20 - < sx ed-source-box @ ed-source-box 16 + @ + >= or
    sy ed-source-box 8 + @ 8 + < or sy ed-mode-box 8 + @ >= or if exit then
    c 32 < c 126 > or if 63 to c then
    c 32 - 16 mod 10 * s>f ed-source-rect sf!
    c 32 - 16 / 20 * s>f ed-source-rect 4 + sf! 10e ed-source-rect 8 + sf! 20e ed-source-rect 12 + sf!
    sx s>f ed-graph-glyph-rect sf! sy s>f ed-graph-glyph-rect 4 + sf!
    10 ed-graph-scale s>f ed-graph-glyph-rect 8 + sf!
    20 ed-graph-scale s>f ed-graph-glyph-rect 12 + sf!
    ed-texture ed-source-rect ed-graph-glyph-rect ed-graph-glyph-origin 0e color DrawTexturePro ;

\ Draw source text at any zoom, preserving physical lines and wrapping at sixty cells.
: ed-graph-text-at ( address bytes x y color -- )
    {: address bytes x y color | col row c :} 0 to col 0 to row
    bytes 0 ?do address i + c@ to c
        c 10 = if 0 to col row 1+ to row else c 13 <> if
            c 9 = if col 4 + -4 and to col else
                c x col 10 * + y row 20 * + color ed-graph-glyph col 1+ to col
            then col 60 >= if col 60 / row + to row col 60 mod to col then
        then then
    loop ;

\ Draw a separate documentation disclosure row and its optional wrapped comment text.
: ed-graph-doc-view ( index -- )
    {: index | node record x y p finish a n row sx sy shown used :}
    index ed-graph-documentation to record record @ 0= if exit then
    ed-graph-nodes index 64 * + to node node 24 + @ 12 + to x node 32 + @ 34 + to y
    x 4 - y 2 - ed-graph-screen to sy to sx
    sx sy 624 ed-graph-scale 1 max index ed-graph-doc-height ed-graph-scale 1 max $ff403c32 DrawRectangle
    index ed-graph-doc-open? if s" [-] Docs" else s" [+] Docs" then x y $ffdbc7a3 ed-graph-text-at
    index ed-graph-doc-open? 0= if exit then
    record @ to p record 8 + @ to finish 0 to row
    begin p finish < while p finish ed-graph-doc-line to p to n to a
        n 0= if row 1+ to row else
            begin n 0> while a n 60 ed-wrap-row to used to shown
                a shown x y 24 + row 20 * + $ffc9c4ad ed-graph-text-at
                a used + to a n used - to n row 1+ to row
            repeat
        then
    repeat ;

\ Test only the documentation disclosure row; expanded text never acts as a source link.
: ed-graph-doc-hit? ( index x y -- flag )
    {: index x y | node :} index ed-graph-documentation @ 0= if 0 exit then
    ed-graph-nodes index 64 * + to node
    x node 24 + @ 8 + >= x node 24 + @ node 40 + @ + 8 - < and
    y node 32 + @ 32 + >= and y node 32 + @ 56 + < and ;

\ Draw a definition's source with clickable dependency tokens highlighted and underlined.
: ed-graph-source-view ( index -- )
    {: index | node info link x y col row c sx sy :}
    ed-graph-nodes index 64 * + to node index ed-graph-detail to info
    node 24 + @ 12 + to x node 32 + @ index ed-graph-content-offset + to y
    info @ if info @ info 8 + @ over - x y $ffebe3d9 ed-graph-text-at else
        s" No retained source for this definition" x y $ffefc998 ed-graph-text-at
    then
    ed-graph-link-count @ 0 ?do ed-graph-links i 32 * + to link link @ index = if
        info @ link 16 + @ ed-graph-source-cell to row to col
        link 8 + @ ed-entry-data if $ff8dd6a6 else $ffe2b783 then to c
        link 24 + @ 0 ?do
            link 16 + @ i + c@ x col 10 * + y row 20 * + c ed-graph-glyph
            x col 10 * + y row 20 * + 18 + ed-graph-screen to sy to sx
            sx sy sx 9 ed-graph-scale + sy c DrawLine
            col 1+ to col col 60 >= if 0 to col row 1+ to row then
        loop
    then loop ;

\ Read an allocation's full extent without mistaking a whole data segment for one object.
: ed-graph-data-size ( address -- bytes )
    dup ed-data-region ?dup if nip 16 + @ else 'DATA @d >DATA @d + swap - 128 min then ;

\ Format sixteen bytes from a data object as offset, hex, ASCII, and volatility.
: ed-graph-data-row ( address bytes base -- )
    {: address bytes base | marked :} address base - 8 .hex space
    bytes 0 ?do address i + c@ 2 .hex loop 16 bytes - 2* spaces space
    address bytes ed-memory-ascii 16 bytes - spaces space
    0 to marked bytes 0 ?do address i + ed-volatile? if marked 1+ to marked then loop
    marked bytes = if 86 else marked if 118 else 46 then then emit ;

\ Render a live allocation object with paging, pointer exploration, and watch controls.
: ed-graph-data-view ( index -- )
    {: index | node info x y address bytes offset count :}
    ed-graph-nodes index 64 * + to node index ed-graph-detail to info
    node 24 + @ 12 + to x node 32 + @ index ed-graph-content-offset + to y node @ to address
    address ed-graph-data-size to bytes info 32 + @ bytes 1- 0 max min 16 / 16 * to offset
    offset info 32 + ! ed-panel ed-format bytes . s" bytes @+" type address 'DATA @d - 8 .hex
    address ed-data-region ?dup if 24 + @ 2 and else address ed-volatile? then
    if s"  volatile" else s"  saved" then type
    ed-formatted x y $ffb1dfbd ed-graph-text-at
    8 0 do bytes offset - i 16 * - 16 min 0 max to count count if
        ed-panel ed-format address offset + i 16 * + count address ed-graph-data-row
        ed-formatted x y 24 + i 20 * + $ffebe3d9 ed-graph-text-at
    then loop
    s" [<] [>] [MEMORY] [WATCH]   click pointer: follow" x y 224 + $ff8dd6a6 ed-graph-text-at ;

\ Draw a complete definition or allocation object at its retained world position.
: ed-graph-object ( index -- )
    {: index | node rect x y color :} index ed-graph-visible? 0= if exit then ed-graph-nodes index 64 * + to node index ed-graph-rectangle to rect
    rect @ rect 16 + @ + ed-source-box @ < rect @ ed-source-box @ ed-source-box 16 + @ + > or
    rect 8 + @ rect 24 + @ + ed-source-box 8 + @ 24 + < or rect 8 + @ ed-mode-box 8 + @ >= or if exit then
    node 8 + @ if $ff3a5031 else $ff403127 then to color
    rect ed-rectangle@ color DrawRectangle
    rect @ rect 8 + @ rect 16 + @ 28 ed-graph-scale 1 max
    index ed-graph-selected @ = if $ff775a3c else $ff55402d then DrawRectangle
    node 24 + @ 12 + to x node 32 + @ 4 + to y ed-panel ed-format
    node 8 + @ if node @ ed-data-owner ?dup if .name else s" allocated data" type then else node @ .name then
    ed-formatted 54 min x y $ffefc998 ed-graph-text-at
    node 56 + @ 1 and if s" [-]" else s" [+]" then node 24 + @ 588 + y $ffefc998 ed-graph-text-at
    ed-graph-zoom 128 < if exit then
    index ed-graph-doc-view
    node 8 + @ if index ed-graph-data-view else index ed-graph-source-view then ;

\ Intersect a ray from a rectangle's center with its border.
: ed-graph-border ( dx dy node -- x y )
    {: dx dy node | x y width height :}
    node 40 + @ to width node 48 + @ to height
    node 24 + @ width 2 / + to x node 32 + @ height 2 / + to y
    dx abs height * dy abs width * >= dx 0<> and if
        x dx 0< if width 2 / negate else width 2 / then +
        y dy width * dx abs 2* / +
    else dy if x dx height * dy abs 2* / +
        y dy 0< if height 2 / negate else height 2 / then + else x y then then ;

\ Make recursive references visible as a loop outside the definition object.
: ed-graph-self-connector ( index -- )
    {: index | rect x y top middle offset color :} index ed-graph-rectangle to rect
    rect @ rect 16 + @ + to x rect 8 + @ to top top rect 24 + @ 2 / + to y
    rect @ rect 16 + @ 2 / + to middle 24 ed-graph-scale 12 max to offset
    ed-graph-nodes index 64 * + 8 + @ if $ff8dd6a6 else $ffe2b783 then to color
    x y x offset + y color DrawLine x offset + y x offset + top offset - color DrawLine
    x offset + top offset - middle top offset - color DrawLine middle top offset - middle top color DrawLine
    middle top middle 5 - top 8 - color DrawLine middle top middle 5 + top 8 - color DrawLine ;

\ Compute visible connector endpoints between two definition or allocation objects.
: ed-graph-endpoints ( from target -- x1 y1 x2 y2 )
    {: from target | a b dx dy :} ed-graph-nodes from 64 * + to a ed-graph-nodes target 64 * + to b
    from target = if
        a 24 + @ a 40 + @ + a 32 + @ a 48 + @ 2 / + ed-graph-screen to dy to dx
        dx dy dx 24 ed-graph-scale 12 max + dy exit
    then
    b 24 + @ b 40 + @ 2 / + a 24 + @ a 40 + @ 2 / + - to dx
    b 32 + @ b 48 + @ 2 / + a 32 + @ a 48 + @ 2 / + - to dy
    dx dy a ed-graph-border ed-graph-screen
    dx negate dy negate b ed-graph-border ed-graph-screen ;

\ Draw a directed connector whose arrow can be followed to its destination.
: ed-graph-connector ( from target -- )
    {: from target | x1 y1 x2 y2 color sx sy :}
    from target = if from ed-graph-self-connector exit then
    from target ed-graph-endpoints to y2 to x2 to y1 to x1
    ed-graph-nodes target 64 * + 8 + @ if $ff8dd6a6 else $ffe2b783 then to color
    x1 y1 x2 y2 color DrawLine
    x2 x1 - dup if dup abs / else drop 0 then to sx
    y2 y1 - dup if dup abs / else drop 0 then to sy
    x2 x1 - abs y2 y1 - abs >= if
        x2 y2 x2 sx 9 * - y2 5 - color DrawLine
        x2 y2 x2 sx 9 * - y2 5 + color DrawLine
    else x2 y2 x2 5 - y2 sy 9 * - color DrawLine
        x2 y2 x2 5 + y2 sy 9 * - color DrawLine then ;

\ Test a point against a connector using a bounded projection in screen pixels.
: ed-graph-edge-hit? ( mx my from target -- flag )
    {: mx my from target | x1 y1 x2 y2 dx dy size projection :}
    from target ed-graph-endpoints to y2 to x2 to y1 to x1
    x2 x1 - to dx y2 y1 - to dy dx dup * dy dup * + to size size 0= if 0 exit then
    mx x1 - dx * my y1 - dy * + 0 max size min to projection
    mx x1 dx projection * size / + - dup *
    my y1 dy projection * size / + - dup * + 49 <= ;

\ Draw the entire opened graph in a freely pannable and zoomable source-side canvas.
: ed-graph-view ( -- )
    {: | edge :}
    s" SOURCE  [GRAPH]  [BACK]  [FIT]  [REFRESH]  drag: pan / move; Ctrl-wheel: zoom" ed-source-box ed-rectangle@ ed-box 2drop 2drop
    ed-graph-fit-pending @ if ed-graph-fit then ed-graph-focus-pending @ if ed-graph-focus then
    ed-source-box @ ed-source-box 8 + @ 24 + ed-source-box 16 + @ ed-source-box 24 + @ 50 - BeginScissorMode
    ed-graph-edge-count @ 0 ?do ed-graph-edges i 16 * + to edge edge ed-graph-edge-visible? if edge @ edge 8 + @ ed-graph-connector then loop
    ed-graph-count @ 0 ?do i ed-graph-selected @ <> if i ed-graph-object then loop
    ed-graph-count @ if ed-graph-selected @ ed-graph-object then EndScissorMode
    ed-graph-truncated @ if s" Canvas limit reached (512 objects, 2048 edges, 8192 source links)" ed-message then ;

\ Find the topmost object under a world-space pointer.
: ed-graph-hit ( x y -- index|-1 )
    {: x y | index :} ed-graph-count @ if ed-graph-selected @ ed-graph-visible? if
        x y ed-graph-nodes ed-graph-selected @ 64 * + 24 + ed-inside if ed-graph-selected @ exit then
    then then ed-graph-count @ to index begin index 0> while index 1- to index
        index ed-graph-visible? if
        x y ed-graph-nodes index 64 * + 24 + ed-inside if index exit then then
    repeat -1 ;

\ Follow a data pointer as another allocation object on the same canvas.
: ed-graph-follow-data ( owner address -- )
    {: owner address | target saved :} ed-graph-origin @ to saved owner ed-graph-origin ! owner ed-graph-grow
    address ed-graph-data to target owner target ed-graph-edge ed-graph-prepare saved ed-graph-origin !
    target ed-graph-select target ed-graph-grow ed-graph-visibility 1 ed-graph-focus-pending ! ;

\ Page, inspect, watch, or follow a pointer in a live allocation object.
: ed-graph-data-click ( index x y -- )
    {: index x y | node info address bytes offset column row record :}
    ed-graph-nodes index 64 * + to node index ed-graph-detail to info node @ to address
    address ed-graph-data-size to bytes info 32 + @ to offset
    x node 24 + @ - 12 - 10 / to column y node 32 + @ - index ed-graph-content-offset - to row
    row 220 >= if
        column 4 < if offset 128 - 0 max info 32 + ! else
        column 8 < if offset 128 + bytes 1- 0 max min 16 / 16 * info 32 + ! else
        column 17 < if address offset + ed-data-go else
        column 25 < if address ed-data-region to record record if
            address ed-watch-at 0< if record 0 ed-data-watch-name drop else record ed-data-unwatch-name then
        else address 0 ed-data-watch then
        then then then then exit
    then
    row 24 < row 184 >= or if exit then row 24 - 20 / 16 * offset + to offset
    offset bytes >= if exit then
    column 9 >= column 41 < and if column 9 - 2 / 8 / 8 * offset + to offset then
    address offset + dup cell ed-data? if dup @ 1 ed-data? if @ index swap ed-graph-follow-data exit then then
    ed-data-go ;

\ Follow an inline source dependency from the definition object that owns it.
: ed-graph-source-click ( index x y -- )
    {: index x y | node column row token :} ed-graph-nodes index 64 * + to node
    x node 24 + @ - 12 - to column y node 32 + @ - index ed-graph-content-offset - to row
    column 0< row 0< or if exit then
    index column 10 / row 20 / ed-graph-source-byte to token token if
        index token ed-graph-source-link ?dup if index swap ed-graph-follow drop then
    then ;

\ Route graph clicks to source links, data mirrors, edge walking, and free-space dragging.
: ed-graph-click ( mx my clear -- handled )
    {: mx my clear | x y index node edge :}
    my ed-source-box 8 + @ 24 + < if mx ed-source-box @ - to x
        x 80 < if ed-graph-text else
        x 160 >= x 240 < and if ed-graph-back else
        x 240 >= x 310 < and if ed-graph-fit else
        x 310 >= x 420 < and if ed-graph-refresh then then then then -1 exit
    then
    my ed-mode-box 8 + @ >= if 0 exit then
    mx my ed-graph-world to y to x x y ed-graph-hit to index
    index 0< 0= if ed-graph-nodes index 64 * + to node
        clear if node 8 + @ if node @ ed-data-owner else node @ then
            ?dup if ed-graph-locate 0 ed-graph-active ! then -1 exit
        then index ed-graph-select
        y node 32 + @ - 28 < x node 24 + @ - 580 >= and if
            index ed-graph-branch-toggle -1 exit
        then
        index x y ed-graph-doc-hit? if index ed-graph-doc-toggle -1 exit then
        ed-graph-zoom 512 < if index ed-graph-grow ed-graph-visibility 1 ed-graph-focus-pending ! -1 exit then
        y node 32 + @ - 28 < if
            mx my 2 index ed-graph-drag-start
        else node 8 + @ if index x y ed-graph-data-click else index x y ed-graph-source-click then then
        -1 exit
    then
    clear 0= if ed-graph-edge-count @ 0 ?do ed-graph-edges i 16 * + to edge
        edge ed-graph-edge-visible? if mx my edge @ edge 8 + @ ed-graph-edge-hit? if
            edge 8 + @ dup ed-graph-select ed-graph-grow ed-graph-visibility 1 ed-graph-focus-pending ! -1 unloop exit
        then then
    loop mx my 1 0 ed-graph-drag-start then -1 ;

\ Map a physical source row from current viewport coordinates.
: ed-source-position ( y -- position )
    {: y | p :} ed-top @ to p y ed-source-text-box 8 + @ - 28 - 20 / 0 max 0 ?do
        p ed-eol dup ed-length @ < if 1+ then to p
    loop p ;

\ Resolve a displayed data-stack row using the same slice and saved top as its view.
: ed-stack-value ( row -- value )
    {: row | n base first index rows :}
    trapped? if 24 debug-cell @ else DS0 @d then to base
    ed-context 80 + @ base - cell / to n trapped? 0= if n 1- to n then
    n 0< n |STACK| |PAGE| * cell / > or s" invalid saved data stack" ?err
    ed-data-box 24 + @ 32 - 20 / 1- 1 max to rows
    n ed-stack-scroll @ - 0 max to index index rows - 0 max to first
    first row + dup index >= over first < or s" no stack value on this row" ?err to index
    index n 1- = trapped? and if ed-context 104 + @ else base index 1+ cells + @ then ;

\ Handle gutter, graph, memory, register-pointer, and debugger-list clicks.
: ed-debug-click ( mx my clear -- handled )
    {: mx my clear | row record index a node :}
    mx my ed-memory-box ed-inside if
        my ed-memory-box 8 + @ - to row
        ed-data-list-active @ if
            row 24 < if 0 ed-data-list-active ! -1 exit then
            row 28 >= if row 28 - 40 / ed-data-list-top @ + ed-data-list-entry ?dup if
                clear if @ ed-locate else ed-data-open then
            then then -1 exit
        then
        row 24 < if
            mx ed-memory-box @ - 10 / to index
            index 6 >= index 9 < and if ed-data-back then
            index 10 >= index 15 < and if ed-memory-selected @ ed-data-follow then
            index 16 >= index 22 < and if ed-memory-selected @ ed-data-mode then
            index 30 >= if s" " ed-data-browse -1 exit then
            index 23 >= index 30 < and if
                ed-memory-selected @ ed-data-owner dup 0= s" no named owner for selected data" ?err ed-graph-build
            then -1 exit
        then
        row 208 >= row 228 < and if
            ed-memory-selected @ ed-data-owner dup 0= s" no named allocation at this address" ?err ed-locate -1 exit
        then
        row 48 - 20 / to index
        row 48 >= index 8 < and if
            ed-memory @ index cells + to a a 1 ed-data? 0= if -1 exit then a ed-memory-selected !
            mx ed-memory-box @ - 28 < if a clear ed-data-watch else
                clear mx ed-memory-box @ ed-memory-box 16 + @ + 28 - >= or if a ed-data-follow then
            then
        then -1 exit
    then
    mx my ed-break-box ed-inside if
        my ed-break-box 8 + @ - 28 - dup 0< if drop -1 exit then
        20 / ed-break-scroll @ + to row row ed-debug-row-count @ < if
            ed-debug-rows row 16 * + to record record @ to index
            record 8 + @ 1 = if index @ clear if ed-break-clear else ed-break-toggle then then
            record 8 + @ 2 = if index clear if ed-unwatch else ed-watch-toggle then then
        then -1 exit
    then
    mx my ed-calls-box ed-inside my ed-calls-box 8 + @ 24 + < and if
        ed-entry @ dup 0= s" select a word first" ?err ed-graph-build -1 exit
    then
mx my ed-data-box ed-inside clear and if
        my ed-data-box 8 + @ - 48 - dup 0< if drop -1 exit then
        20 / ed-stack-value ed-data-go -1 exit
    then
    mx my ed-register-box ed-inside clear and if
        my ed-register-box 8 + @ - 48 - dup 0< 0= if
            20 / dup 17 < if cells ed-context + @ ed-data-go else drop then
        else drop then -1 exit
    then
    ed-execution-active? ed-graph-active @ 0= and mx my ed-instruction-box ed-inside and if -1 exit then
    mx my ed-source-box ed-inside if
        ed-graph-active @ if mx my clear ed-graph-click exit then
        my ed-source-text-box 8 + @ 24 + < if
            mx ed-source-text-box @ - 90 >= if ed-graph-toggle then -1 exit
        then
        mx my ed-source-text-box ed-inside
        mx ed-source-text-box @ 28 + < and my ed-source-text-box 8 + @ 28 + >= and if my ed-source-position clear ed-source-break -1 exit then
    then 0 ;

\ Keep memory, call navigation, and breakpoints in the right sidebar.
: ed-navigation-panels ( -- )
    {: | x y cols rows :}
    ed-memory-panel
    s" CALL FLOW  click: graph" ed-calls-box ed-rectangle@ ed-box
    to rows to cols to y to x
    ed-calls ed-calls-length @ ed-call-scroll @ ed-skip-rows x y cols rows $ffb6d5ef ed-draw-text
    s" BREAKPOINTS / WATCHES" ed-break-box ed-rectangle@ ed-box
    to rows to cols to y to x ed-panel ed-format ed-debug-controls
    ed-formatted ed-break-scroll @ ed-skip-rows x y cols rows $ffefc998 ed-draw-text ;

\ Draw visually wrapped transcript rows, preserving every original output byte.
: ed-history-panel ( -- )
    {: | x y cols rows first slot :}
    s" TRANSCRIPT  PgUp/PgDn: scroll" ed-history-box ed-rectangle@ ed-box
    to rows to cols to y to x ed-history-box 24 + @ 58 - 20 / 0 max to rows cols ed-wrap-update
    ed-log-scroll @ ed-wrap-count @ rows - 0 max min ed-log-scroll !
    ed-wrap-count @ rows - ed-log-scroll @ - 0 max to first
    rows 0 ?do first i + ed-wrap-count @ < if
        ed-wrap-index @ first i + 16 * + to slot
        ed-log @ slot @ + slot 8 + @ x y i 20 * + cols 1 $ffebe3d9 ed-draw-text
    then loop ;

\ Draw document mode and state at the bottom of the source panel.
: ed-mode-bar ( -- )
    ed-mode-box ed-rectangle@ $ff42352b DrawRectangle
    ed-panel ed-format
    ed-graph-active @ if s" GRAPH " type ed-graph-zoom 100 * 1024 / unsigned-text type s" % " type
    else s" " type then
    ed-mode @ case
        1 of s" INSERT " endof 2 of s" COMMAND " endof
        3 of s" SEARCH " endof s" NORMAL " rot
    endcase type
    ed-path c@ if ed-path ed-counted type else ed-system-buffer @ if s" [system source]" else s" [scratch]" then type then
    ed-dirty? if s"  [+]" type then trapped? if s"  PROGRAM STOPPED" type then
    ed-formatted ed-mode-box @ 8 + ed-mode-box 8 + @ 3 +
    ed-mode-box 16 + @ 16 - 10 / 1 $ffb1dfbd ed-draw-text ;

\ Keep input and its horizontal viewport inside the transcript's own footer.
: ed-repl-bar ( -- )
    {: | x y cols horizontal :}
    ed-repl-box @ 8 + to x ed-repl-box 8 + @ to y
    ed-repl-box 16 + @ 40 - 10 / 1 max to cols
    ed-repl-box ed-rectangle@ $ff42352b DrawRectangle
    ed-mode @ 2 = if s" : " else ed-mode @ 3 = if s" / " else s" > " then then
    x y 3 + 2 1 $ffefc998 ed-draw-text
    ed-line-cursor @ cols - 1+ 0 max to horizontal
    ed-line horizontal + ed-line-length @ horizontal - x 20 + y 3 + cols 1 $ffebe3d9 ed-draw-text
    ed-focus @ if x 20 + ed-line-cursor @ horizontal - 10 * + y 3 + 2 20 $ffb1dfbd DrawRectangle then ;

\ Share one bottom status line between key guidance and operation feedback.
: ed-status-bar ( -- )
    ed-panel ed-format
    s" Tab source/REPL  F4 source/graph  F5 continue F6 abort F9 break F10 step  u undo Ctrl-R redo  :help | " type
    ed-status ed-counted type ed-formatted
    20 ed-height @ 28 - ed-width @ 40 - 10 / 1 $ffb6d5ef ed-draw-text ;

\ Render the workspace without a separate application banner.
: ed-paint ( -- )
    ed-jobs-poll
    GetScreenWidth ed-width ! GetScreenHeight ed-height !
ed-execution-active? if
        ed-execution-pc @ 0= if 0 ed-graph-active ! ed-execution-update then
    then
    ed-width @ ed-height @ ed-layout ed-memory-box @ ed-side-x !
    BeginDrawing $ff181310 ClearBackground
    ed-break-sync ed-graph-active @ if ed-graph-view else
        ed-source-view ed-execution-active? if ed-instruction-view then
    then ed-stacks-panel ed-register-panel ed-navigation-panels ed-history-panel
    ed-width @ 2600 >= if
        ed-history-box @ 6 - 12 4 ed-height @ 52 - $ff665544 DrawRectangle
    else
        12 ed-history-box 8 + @ 6 - ed-side-x @ 20 - 4 $ff665544 DrawRectangle
    then
    ed-mode-bar ed-repl-bar ed-status-bar
    EndDrawing 1 ed-frames +! ;

\ Pull one whitespace-delimited editor command argument without mutating source.
: ed-arg ( -- a n )
    {: | start :}
    begin ed-args-n @ if ed-args-a @ c@ 32 <= else 0 then while
        1 ed-args-a +! -1 ed-args-n +!
    repeat ed-args-a @ to start
    begin ed-args-n @ if ed-args-a @ c@ 32 > else 0 then while
        1 ed-args-a +! -1 ed-args-n +!
    repeat start ed-args-a @ start - ;

\ Compare the current editor command's first token.
: ed-is ( a n -- flag ) ed-command-a @ ed-command-n @ compare 0= ;

\ Parse a decimal editor argument, with an explicit diagnostic on failure.
: ed-number ( -- n ) ed-arg number? 0= s" expected a decimal argument" ?err ;

\ Resolve the next command argument as a live dictionary name.
: ed-named ( -- entry ) ed-arg dev-find dup 0= s" dictionary name not found" ?err ;

\ Resolve a named allocation through the secondary dictionary without calling user code.
: ed-data-named ( address length -- record )
    ed-data-find dup 0= s" named data allocation not found" ?err ;

\ Refuse a destructive navigation action until dirty edits have been saved or forced.
: ed-clean ( -- ) ed-nav-clean ;

\ Show editor commands in the permanent session transcript.
: ed-help ( -- )
    s" vi: h j k l w b 0 $ gg G, i a o O, x dd yy p, u / Ctrl-R, /pattern n N.
Switching from source to REPL compiles edits first. Escape leaves insert or REPL. Ctrl-U clears the command line.
:e path / :e! path, :w [path], :q / :q!, :wq. :eval compiles document lines.
:line N / :N / NG jump to a line. :locate name finds a definition. :where name starts references; n/N or :next/:prev step through them.
:source opens all retained source for global /search. :word name jumps to a definition. :calls name / :callers name map actual direct edges.
:b name / :bc name add/clear breakpoints. F9 or the source gutter toggles the containing definition; right click clears. * enabled, o disabled/hit.
:graph name opens a 2D canvas. Click source words or edges to explore; drag node titles to move, background to pan. Ctrl-wheel zooms; Shift-wheel pans sideways; FIT shows all opened objects.
Node Docs rows expand/collapse preceding comments independently of the title's branch control.
Graph: left click word to explore, right click word to open source; data nodes open memory. Wheel scrolls.
:target name maps a variable/value/create data field without executing it. :follow follows the selected cell; :back returns.
Memory: gutter toggles watches; right gutter clears. Select row; PTR follows; MODE cycles change/read/write/RW; GRAPH maps owner.
Right click a register or data-stack value to inspect its data target. :map address accepts a native data address. :watch-toggle slot; :watch-mode slot mode (1 change, 2 read, 4 write, 6 read/write).
:data offset shows allocated data; V marks volatile bytes. Offsets are decimal from 'DATA.
:data name opens named allocation memory. :watch name [length] watches it and opens memory; :unwatch name clears its watches.
:data-words [filter] lists the separate data dictionary; click an allocation to inspect, right click for source.
:data-source [name] opens its declaration; click the allocation label below the memory cells for source.
:volatile name marks its data volatile; data-volatile marks the latest data word, like immediate marks code.
:watch offset length / :unwatch slot remain available for numeric ranges and slots.
REPL: { source } launches a background copy of the live image and returns its PID. :jobs lists children; :stop PID terminates one.
REPL: locate name / where name navigate source; where-next / where-prev traverse references. N goto-line jumps to a line.
Stopped execution splits source and SEE output; > marks the next native instruction and the matching source word.
Wheel over SEE scrolls instructions; Shift-wheel scrolls long operands. F10 follows execution again.
REPL: ['] word watch-run tracks decoded accesses and stops on the enabled watch mode. F5 resumes; F10 steps.
:history lists command IDs; :replay first [last] replays original commands in order.
:history-write path exports replayable commands; :log-write path exports all output.
:log-clear or Ctrl-L clears the displayed transcript; history and the complete log remain retained.
Drag the source/transcript divider to resize. Transcript wraps; source scrolls horizontally.
PgUp/PgDn scroll the complete transcript; Ctrl-PgUp/PgDn scroll stacks. REPL Up/Down recalls editable history.
Monitored execution stops after 100000 instructions; adjust ed-watch-budget to change it.
" type ;

\ Execute an editor command; Firth REPL text continues through the native compiler.
: ed-ex ( a n -- )
    {: | first :}
    ed-args-n ! ed-args-a ! ed-arg ed-command-n ! ed-command-a !
    s" help" ed-is if ed-help exit then
    s" jobs" ed-is if jobs exit then
    s" stop" ed-is if ed-number job-stop exit then
    s" e" ed-is if ed-clean ed-arg ed-open exit then
    s" e!" ed-is if ed-arg ed-open exit then
    s" w" ed-is s" wq" ed-is or if
        ed-arg dup if dup 255 > s" path exceeds 255 bytes" ?err dup ed-path c! ed-path 1+ swap move else 2drop then
        ed-write s" wq" ed-is if trapped? s" abort or continue the program before closing" ?err 1 ed-quitting ! then exit
    then
    s" q" ed-is if ed-clean trapped? s" abort or continue the program before closing" ?err 1 ed-quitting ! exit then
    s" q!" ed-is if trapped? s" abort or continue the program before closing" ?err 1 ed-quitting ! exit then
    s" word" ed-is s" locate" ed-is or if ed-named ed-locate exit then
    s" where" ed-is if ed-named ed-where exit then
    s" next" ed-is if 1 ed-reference-step exit then
    s" prev" ed-is if -1 ed-reference-step exit then
    s" line" ed-is if ed-number ed-goto-line exit then
    ed-command-n @ if ed-command-a @ c@ dup 48 >= swap 57 <= and if
        ed-command-a @ ed-command-n @ number? 0= s" invalid line number" ?err ed-goto-line exit
    then then
    s" source" ed-is if ed-clean ed-system-source exit then
    s" calls" ed-is if ed-named ed-call-map exit then
    s" callers" ed-is if ed-named ed-caller-map exit then
    s" b" ed-is if ed-named ed-break-set exit then
    s" bc" ed-is if ed-named ed-break-clear exit then
    s" clear" ed-is if ed-break-clear-all exit then
    s" graph" ed-is if ed-arg dup if dev-find dup 0= s" unknown graph word" ?err ed-graph-open else 2drop ed-graph-toggle then exit then
    s" graph-refresh" ed-is if ed-graph-refresh exit then
    s" graph-fit" ed-is if ed-graph-fit exit then
    s" text" ed-is if ed-graph-text exit then
    s" graph-back" ed-is if ed-graph-back exit then
    s" target" ed-is if ed-arg ed-data-named ed-data-open exit then
    s" data-words" ed-is if ed-arg ed-data-browse exit then
    s" data-source" ed-is if ed-arg dup if ed-data-named @ else
        2drop ed-memory-selected @ ed-data-owner dup 0= s" no named allocation at this address" ?err
    then ed-locate exit then
    s" volatile" ed-is if ed-arg ed-data-named ed-data-mark-volatile exit then
    s" map" ed-is if ed-number ed-data-go exit then
    s" follow" ed-is if ed-memory-selected @ ed-data-follow exit then
    s" back" ed-is if ed-data-back exit then
    s" watch-toggle" ed-is if ed-number ed-watch-toggle exit then
    s" watch-mode" ed-is if ed-number to first ed-number first ed-watch-mode! exit then
    s" data" ed-is if
        ed-arg 2dup number? if nip nip 'DATA @d + ed-data-go else drop ed-data-named ed-data-open then exit
    then
    s" watch" ed-is if
        ed-arg 2dup number? if nip nip 'DATA @d + ed-number ed-watch drop else
            drop ed-data-named to first ed-arg dup if number? 0= s" invalid watch length" ?err else 2drop 0 then
            first swap ed-data-watch-name drop
        then exit
    then
    s" unwatch" ed-is if
        ed-arg 2dup number? if nip nip ed-unwatch else drop ed-data-named ed-data-unwatch-name then exit
    then
    s" eval" ed-is if ed-eval-document exit then
    s" replay" ed-is if
        ed-number to first ed-arg dup if number? 0= s" invalid last history id" ?err else 2drop first then
        first swap ed-replay-range exit
    then
    s" history-write" ed-is if ed-arg ed-history-write exit then
    s" log-write" ed-is if ed-arg ed-transcript-write exit then
    s" log-clear" ed-is if ed-log-clear exit then
    s" history" ed-is if
        ed-history @ begin dup while
            dup 16 + @ . dup 48 + @ if 58 emit then dup 56 + over 24 + @ type cr @
        repeat drop exit
    then
    s" unknown editor command; :help lists commands" errmsg! -2 throw ;

\ Report caught GUI/model failures without losing the native REPL stacks.
: ed-caught ( code -- )
    dup if @errmsg dup if ed-message else 2drop s" operation failed" ed-message then
        s" editor: " type ed-status ed-counted type space . cr
    else drop then ;

\ Run one editor command as a history entry and retain it for exact replay.
: ed-ex-record ( a n -- )
    2dup ed-record 1 ed-history-last @ 48 + !
    2dup ed-args-n ! ed-args-a ! ed-arg s" replay" compare 0= if 2 ed-history-last @ 48 + ! then
    ['] ed-ex catch ed-caught ;

\ Insert one byte into the command line at its current cursor.
: ed-line-insert ( c -- )
    {: | c p :}
    to c ed-line-length @ 256 >= if s" command line is full" ed-message exit then
    ed-line-length @ to p begin p ed-line-cursor @ > while
        p 1- to p ed-line p + c@ ed-line p 1+ + c!
    repeat c ed-line ed-line-cursor @ + c! 1 ed-line-length +! 1 ed-line-cursor +! ;

\ Delete one byte before the command insertion cursor.
: ed-line-backspace ( -- )
    ed-line-cursor @ if
        ed-line ed-line-cursor @ + ed-line ed-line-cursor @ + 1- ed-line-length @ ed-line-cursor @ - move
        -1 ed-line-length +! -1 ed-line-cursor +!
    then ;

\ Submit the command/search line or queue a native Firth REPL command.
: ed-submit ( -- )
    ed-mode @ 3 = if
        ed-line-length @ if
            ed-line-length @ 255 min dup ed-search c! ed-line ed-search 1+ rot move
        then
        1 ed-find drop 0 ed-mode ! 0 ed-focus !
    else ed-mode @ 2 = if
        ed-line ed-line-length @ ed-ex-record 0 ed-mode ! 0 ed-focus !
    else ed-line ed-line-length @ ed-queue then then
    0 ed-line-length ! 0 ed-line-cursor ! ;

\ Begin entering an editor command or a source search.
: ed-prompt ( mode -- ) dup 3 = if 0 ed-reference-active ! then ed-mode ! 1 ed-focus ! 0 ed-line-length ! 0 ed-line-cursor ! ;

\ Enter insert mode with one snapshot for the complete insert session.
: ed-insert-mode ( -- ) ed-checkpoint 0 ed-count ! 1 ed-mode ! ;

\ Yank the cursor's physical line, including its newline if present.
: ed-yank-line ( -- )
    {: | start :}
    ed-cursor @ ed-bol to start start ed-eol dup ed-length @ < if 1+ then start -
    dup ed-yanked ! ed-buffer start + ed-yank rot move ;

\ Apply one normal-mode vi action, retaining pending g/d/y operators.
: ed-normal-key ( c -- )
    {: | c count :}
    to c ed-count @ 1 max to count
    c 49 >= c 57 <= and c 48 = ed-count @ 0> and or if
        ed-count @ 10 * c 48 - + 10000 min ed-count ! exit
    then
    ed-prefix @ if
        ed-prefix @ c = if
            c 103 = if 0 ed-cursor ! then
            c 100 = if ed-checkpoint count 0 do ed-yank-line ed-cursor @ ed-bol ed-yanked @ ed-delete loop then
            c 121 = if ed-yank-line then
        then 0 ed-prefix ! 0 ed-count ! exit
    then
    c 103 = c 100 = or c 121 = or if c ed-prefix ! exit then
    c 105 = if ed-insert-mode exit then
    c 97 = if ed-cursor @ ed-eol ed-cursor @ > if 1 ed-cursor +! then ed-insert-mode exit then
    c 111 = c 79 = or if
        ed-insert-mode ed-cursor @ c 111 = if ed-eol else ed-bol then ed-cursor !
        10 io-byte c! io-byte 1 ed-insert c 79 = if -1 ed-cursor +! then exit
    then
    c 58 = if 2 ed-prompt exit then c 47 = if 3 ed-prompt exit then
    c 117 = if ed-undo-edit exit then
    c 71 = if ed-count @ if ed-count @ ed-goto-line else ed-length @ ed-cursor ! then 0 ed-count ! exit then
    c 112 = if ed-checkpoint ed-cursor @ ed-eol dup ed-length @ < if 1+ then ed-cursor ! ed-yank ed-yanked @ ed-insert exit then
    count 0 do
        c 104 = if ed-cursor @ 1- 0 max ed-cursor ! then
        c 108 = if ed-cursor @ 1+ ed-length @ min ed-cursor ! then
        c 106 = if ed-down then c 107 = if ed-up then
        c 119 = if ed-word-next then c 98 = if ed-word-prev then
        c 48 = if ed-cursor @ ed-bol ed-cursor ! then c 36 = if ed-cursor @ ed-eol ed-cursor ! then
        c 110 = if 1 ed-search-next then c 78 = if -1 ed-search-next then
        c 120 = if i 0= if ed-checkpoint then ed-cursor @ 1 ed-delete then
    loop 0 ed-count ! ;

\ Test the narrow draggable divider between the two main workspace panels.
: ed-divider? ( mx my -- flag )
    {: mx my :}
    ed-width @ 2600 >= if
        mx ed-source-box @ ed-source-box 16 + @ + >=
        mx ed-history-box @ < and my 12 >= and my ed-height @ 40 - < and
    else
        my ed-source-box 8 + @ ed-source-box 24 + @ + >=
        my ed-history-box 8 + @ < and mx 12 >= and mx ed-side-x @ 8 - < and
    then ;

\ Use panel geometry for mouse focus, independent scrolling, and divider resizing.
: ed-mouse ( -- )
    {: | mx my wheel p col target finish :}
    GetMouseX to mx GetMouseY to my GetMouseWheelMove f>s to wheel
    ed-graph-drag @ if
        MOUSE_BUTTON_LEFT IsMouseButtonDown MOUSE_BUTTON_MIDDLE IsMouseButtonDown or if
            mx my ed-graph-drag-update exit
        else 0 ed-graph-drag ! then
    then
    ed-graph-active @ mx my ed-source-box ed-inside and if
        MOUSE_BUTTON_MIDDLE IsMouseButtonPressed if mx my 1 0 ed-graph-drag-start exit then
    then
    wheel if
        mx my ed-history-box ed-inside if
            ed-log-scroll @ wheel 3 * + 0 max ed-log-scroll !
        else mx my ed-calls-box ed-inside if
            ed-call-scroll @ wheel 3 * - 0 max ed-call-scroll !
        else mx my ed-memory-box ed-inside if
            ed-data-list-active @ if
                ed-data-list-top @ wheel 3 * - 0 max ed-data-list-top !
            else ed-memory @ wheel 24 * - ed-memory ! then
        else mx my ed-break-box ed-inside if
            ed-break-scroll @ wheel 3 * - 0 max ed-break-scroll !
        else ed-execution-active? ed-graph-active @ 0= and mx my ed-instruction-box ed-inside and if
            KEY_LEFT_SHIFT IsKeyDown KEY_RIGHT_SHIFT IsKeyDown or if
                ed-instruction-left @ wheel 6 * - 0 max 512 min ed-instruction-left !
            else ed-instruction-top @ wheel 3 * - 0 max ed-instruction-top ! then
        else mx my ed-source-box ed-inside if
            ed-graph-active @ if KEY_LEFT_CONTROL IsKeyDown KEY_RIGHT_CONTROL IsKeyDown or if mx my wheel ed-graph-zoom-at else KEY_LEFT_SHIFT IsKeyDown KEY_RIGHT_SHIFT IsKeyDown or if wheel 60 * 0 ed-graph-pan else 0 wheel 60 * ed-graph-pan then then else
                wheel abs 3 * 0 do wheel 0> if ed-up else ed-down then loop
            then
        else
            mx my ed-data-box ed-inside mx my ed-return-box ed-inside or if
                ed-stack-scroll @ wheel 3 * + 0 max ed-stack-scroll !
            then
        then then then then then then
    then
    MOUSE_BUTTON_LEFT IsMouseButtonDown 0= if 0 ed-dragging ! then
    ed-dragging @ if
        ed-width @ 2600 >= if mx 12 - 100 * ed-side-x @ 24 - / else my 12 - 100 * ed-height @ 60 - / then
        20 max 80 min ed-source-share ! exit
    then
    MOUSE_BUTTON_RIGHT IsMouseButtonPressed if mx my -1 ed-debug-click drop exit then
    MOUSE_BUTTON_LEFT IsMouseButtonPressed if
        0 ed-yield-pending !
        mx my ed-divider? if 1 ed-dragging ! exit then
        mx my ed-repl-box ed-inside if ed-focus-repl exit then
        mx my ed-mode-box ed-inside if ed-graph-text 0 ed-focus ! exit then
        mx my 0 ed-debug-click if exit then
        mx my ed-source-text-box ed-inside my ed-source-text-box 8 + @ 28 + >= and if
            0 ed-focus ! ed-top @ to p my ed-source-text-box 8 + @ - 28 - 20 / 0 do
                p ed-eol dup ed-length @ < if 1+ then to p
            loop
            mx ed-source-text-box @ - 98 - 10 / 0 max ed-source-left @ + to target
            0 to col p ed-eol to finish
            begin p finish < col target < and while
                ed-buffer p + c@ 9 = if col 4 + -4 and to col else col 1+ to col then p 1+ to p
            repeat p ed-cursor !
        then
    then ;

\ Navigate the canvas without sending editing keys to the hidden source buffer.
: ed-graph-key ( character -- )
    {: character :}
    character 58 = if 2 ed-prompt exit then
    character 102 = if ed-graph-fit exit then
    character 98 = if ed-graph-back exit then
    character 48 = if ed-graph-focus exit then
    character 104 = if 80 0 ed-graph-pan exit then
    character 108 = if -80 0 ed-graph-pan exit then
    character 106 = if 0 -80 ed-graph-pan exit then
    character 107 = if 0 80 ed-graph-pan exit then
    character 43 = character 61 = or character 45 = or if
        ed-source-box @ ed-source-box 16 + @ 2 / +
        ed-source-box 8 + @ ed-source-box 24 + @ 2 / +
        character 45 = if -1 else 1 then ed-graph-zoom-at
    then ;

\ Handle navigation and text events without borrowing the program's floating stack.
: ed-input ( -- )
    {: | ctrl :}
    ed-evaluating @ ed-eval-finishing @ or trapped? 0<> ed-eval-trapped @ = and
    ed-yield-pending @ 0= and if exit then
    ed-mouse
    KEY_F4 IsKeyPressed if ed-graph-toggle then
    KEY_F5 IsKeyPressed if s" ed-continue" ed-queue then
    KEY_F6 IsKeyPressed if ed-compile-failed s" ed-abort" ed-queue then
    KEY_F10 IsKeyPressed if s" ed-step" ed-queue then
    KEY_F9 IsKeyPressed if ed-cursor @ 0 ed-source-break then
    KEY_PAGE_UP IsKeyPressed if KEY_LEFT_CONTROL IsKeyDown if 3 ed-stack-scroll +! else 10 ed-log-scroll +! then then
    KEY_PAGE_DOWN IsKeyPressed if KEY_LEFT_CONTROL IsKeyDown if ed-stack-scroll @ 3 - 0 max ed-stack-scroll ! else ed-log-scroll @ 10 - 0 max ed-log-scroll ! then then
    KEY_TAB IsKeyPressed if ed-mode @ 1 = if 9 io-byte c! io-byte 1 ed-insert else ed-focus @ if 0 ed-focus ! else ed-focus-repl then then then
    KEY_ESCAPE IsKeyPressed if 0 ed-mode ! 0 ed-focus ! 0 ed-prefix ! 0 ed-count ! then
    KEY_LEFT_CONTROL IsKeyDown KEY_RIGHT_CONTROL IsKeyDown or to ctrl
    ctrl KEY_R IsKeyPressed and if ed-redo-edit then
    ctrl KEY_U IsKeyPressed and if 0 ed-line-length ! 0 ed-line-cursor ! then
    ctrl KEY_L IsKeyPressed and if ed-log-clear then
    ed-focus @ 0= ed-graph-active @ and if
        KEY_LEFT IsKeyPressed if 80 0 ed-graph-pan then
        KEY_RIGHT IsKeyPressed if -80 0 ed-graph-pan then
        KEY_UP IsKeyPressed if 0 80 ed-graph-pan then
        KEY_DOWN IsKeyPressed if 0 -80 ed-graph-pan then
        begin GetCharPressed dup while
            ctrl if drop else ed-focus @ if ed-line-insert else ed-graph-key then then
        repeat drop exit
    then
    ed-focus @ if
        KEY_UP IsKeyPressed if -1 ed-recall then KEY_DOWN IsKeyPressed if 0 ed-recall then
        KEY_LEFT IsKeyPressed if ed-line-cursor @ 1- 0 max ed-line-cursor ! then
        KEY_RIGHT IsKeyPressed if ed-line-cursor @ 1+ ed-line-length @ min ed-line-cursor ! then
        KEY_HOME IsKeyPressed if 0 ed-line-cursor ! then KEY_END IsKeyPressed if ed-line-length @ ed-line-cursor ! then
        KEY_BACKSPACE IsKeyPressed if ed-line-backspace then
        KEY_ENTER IsKeyPressed if ed-submit then
        begin GetCharPressed dup while ctrl 0= if dup 32 >= over 127 < and if ed-line-insert else drop then else drop then repeat drop
    else
        KEY_LEFT IsKeyPressed if ed-cursor @ 1- 0 max ed-cursor ! then
        KEY_RIGHT IsKeyPressed if ed-cursor @ 1+ ed-length @ min ed-cursor ! then
        KEY_UP IsKeyPressed if ed-up then KEY_DOWN IsKeyPressed if ed-down then
        ed-mode @ 1 = if
            KEY_ENTER IsKeyPressed if 10 io-byte c! io-byte 1 ed-insert then
            KEY_BACKSPACE IsKeyPressed ed-cursor @ 0> and if ed-cursor @ 1- 1 ed-delete then
        then
        begin GetCharPressed dup while
            ctrl if drop else ed-mode @ 1 = if io-byte c! io-byte 1 ed-insert else ed-normal-key then then
        repeat drop
    then ;

\ Process one recorded command; skip replay-control records to avoid self-replay loops.
: ed-replay-next ( -- )
    {: | node :}
    ed-replay @ to node node 0= if exit then
    node ed-replay-last @ = if 0 else node @ then ed-replay !
    node 48 + @ 2 = if exit then
    node 56 + node 24 + @ node 48 + @ if ed-ex-record else ed-queue then ;

\ Finish a REPL-selected source stream and restore the launcher's input file.
: ed-stream-end ( -- )
    input-fd sys_close, drop ed-original-input @ to input-fd 0 to input-eof ;

\ Read a run-selected file without blocking the graphical REPL at its EOF.
: ed-stream-next ( -- )
    {: | n result :} 0 to n
    begin
        input-fd io-byte 1 sys_read, to result
        result -4 <> if
            result 0< if ed-stream-end s" source read failed" ed-message exit then
            result 0= if ed-stream-end n if ed-pending n ed-queue then exit then
            io-byte c@ 10 = if ed-pending n ed-queue exit then
            n 256 >= if ed-stream-end s" source line exceeds 256 bytes; stream cancelled" ed-message exit then
            io-byte c@ ed-pending n + c! n 1+ to n
        then
    again ;

\ Close the native window and return the same REPL to terminal input.
: ed-close ( -- )
    ed-jobs-close
    0 ed-fork-release ! 0 ed-fork-restore !
    ed-scheduler-off ed-eval-discard
    input-fd ed-original-input @ <> input-fd 0<> and if ed-stream-end then
    0 ed-evaluating ! 0 ed-replay !
    ed-texture UnloadTexture CloseWindow 0 ed-opened !
    0 to cli-reader 0 to cli-writer 0 to debug-filter cli-init ;

\ Wait for input while rendering every panel; native refill owns command execution.
: ed-read ( saved-tos -- n )
    0 ed-runtime-active ! drop 0 ed-ready !
    ed-execution-active? if
        0 ed-graph-active ! ed-execution-update
        ed-execution-entry @ ?dup if ed-call-map then
        ed-watch-hit @ if ed-watch-display then
    else 0 ed-execution-pc ! -1 ed-execution-source ! then
    ed-eval-complete
    ed-history-last @ if ed-log-length @ ed-history-last @ 40 + ! then
    begin
        ed-evaluating @ trapped? 0<> ed-eval-trapped @ = and ed-yield-pending @ 0= and if ed-eval-next then
        ed-replay @ ed-ready @ 0= and if ['] ed-replay-next catch ed-caught then
        ed-ready @ 0= input-fd 0<> and input-fd ed-original-input @ <> and if ed-stream-next then
        ed-paint editor-frame @ ?dup if execute then ['] ed-input catch ed-caught
        GetKeyPressed if 0 ed-yield-pending ! then
        WindowShouldClose if
            ed-dirty? trapped? or if s" save edits or :q!; abort a suspended program before closing" ed-message else 1 ed-quitting ! then
        then
        frame-limit @ if ed-frames @ frame-limit @ >= if
            trapped? 0= if 1 ed-quitting ! then
        then then
        ed-quitting @ if
            ed-close s" " ed-queue
        then
        ed-yield-pending @ ed-ready @ 0= and ed-quitting @ 0= and if
            0 ed-yield-pending ! 1 ed-runtime-active ! ed-watch-active @ if step else cont then
        then
        ed-ready @
    until
    0 ed-yield-pending !
    ed-pending ed-ready @ 1- ed-record
    ed-ready @ 1- {: n :}
    >SOURCE @d n + 1+ #SOURCE @d >= s" retained source storage is full" ?err
    source-origin >SOURCE @d + 'TIB !d ed-pending 'TIB @d n move 10 'TIB @d n + c!
    >SOURCE @d n + 1+ >SOURCE !d n 1+ #TIB !d
    0 >IN !d 0 IN> !d 0 #IN !d 0 'LINE !d 0 #LINE !d n 1+ ;
