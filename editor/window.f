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

\ True while the native window is open.
variable ed-opened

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

\ Optional frame action for automation and workspace extensions.
variable editor-frame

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
    s" SOURCE" ed-source-box ed-rectangle@ ed-box
    to rows to cols to y to x ed-source-box 24 + @ 58 - 20 / 0 max to rows
    0 to ccol ed-cursor @ ed-cursor @ ed-bol ?do
        ed-buffer i + c@ 9 = if ccol 4 + -4 and to ccol else ccol 1+ to ccol then
    loop
    ccol ed-source-left @ < if ccol ed-source-left ! then
    ccol ed-source-left @ - cols 7 - >= if ccol cols 8 - - 0 max ed-source-left ! then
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
        ed-panel ed-format line . ed-formatted x y i 20 * + 6 1 $ff8f918d ed-draw-text
        p ed-eol to finish
        ed-source-left @ ed-text-left !
        ed-buffer p + finish p - x 60 + y i 20 * + cols 6 - 1 $ffebe3d9 ed-draw-text
        0 ed-text-left !
        ed-cursor @ p >= ed-cursor @ finish <= and if
            0 to ccol ed-cursor @ p ?do
                ed-buffer i + c@ 9 = if ccol 4 + -4 and to ccol else ccol 1+ to ccol then
            loop
            ccol ed-source-left @ - to ccol ccol 0 >= ccol cols 6 - < and if
                x 60 + ccol 10 * + y i 20 * + ed-reference-width cols 6 - ccol - min 10 * 19 ed-mode @ 1 = if $778de0b1 else $7799c9ef then DrawRectangle
            then
        then
        finish ed-length @ >= if unloop exit then
        finish 1+ to p line 1+ to line
    loop ;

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


\ Keep memory, call navigation, and breakpoints in the right sidebar.
: ed-navigation-panels ( -- )
    {: | x y cols rows :}
    ed-memory-box s" DATA SPACE  V=volatile" ['] ed-memory-view $ffb1dfbd ed-inspector
    s" CALL FLOW  :calls / :callers" ed-calls-box ed-rectangle@ ed-box
    to rows to cols to y to x
    ed-calls ed-calls-length @ ed-call-scroll @ ed-skip-rows x y cols rows $ffb6d5ef ed-draw-text
    s" BREAKPOINTS / WATCHES" ed-break-box ed-rectangle@ ed-box
    to rows to cols to y to x ed-panel ed-format ed-debug-list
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
    s" Tab source/REPL  F5 continue F6 abort F9 break F10 step  u undo Ctrl-R redo  :help | " type
    ed-status ed-counted type ed-formatted
    20 ed-height @ 28 - ed-width @ 40 - 10 / 1 $ffb6d5ef ed-draw-text ;

\ Render the workspace without a separate application banner.
: ed-paint ( -- )
    GetScreenWidth ed-width ! GetScreenHeight ed-height !
    ed-width @ ed-height @ ed-layout ed-memory-box @ ed-side-x !
    BeginDrawing $ff181310 ClearBackground
    ed-source-view ed-stacks-panel ed-register-panel ed-navigation-panels ed-history-panel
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

\ Refuse a destructive navigation action until dirty edits have been saved or forced.
: ed-clean ( -- ) ed-nav-clean ;

\ Show editor commands in the permanent session transcript.
: ed-help ( -- )
    s" vi: h j k l w b 0 $ gg G, i a o O, x dd yy p, u / Ctrl-R, /pattern n N.
Switching from source to REPL compiles edits first. Escape leaves insert or REPL. Ctrl-U clears the command line.
:e path / :e! path, :w [path], :q / :q!, :wq. :eval compiles document lines.
:line N / :N / NG jump to a line. :locate name finds a definition. :where name starts references; n/N or :next/:prev step through them.
:source opens all retained source for global /search. :word name jumps to a definition. :calls name / :callers name map actual direct edges.
:b name / :bc name add/clear one-shot native breakpoints. F9 toggles the selected word.
:data offset shows allocated data; V marks volatile bytes. Offsets are decimal from 'DATA.
:watch offset length / :unwatch slot set/clear data-change watches (up to 256 bytes).
REPL: locate name / where name navigate source; where-next / where-prev traverse references. N goto-line jumps to a line.
REPL: ['] word watch-run traces execution until data changes. F5 resumes; F10 steps.
:history lists command IDs; :replay first [last] replays original commands in order.
:history-write path exports replayable commands; :log-write path exports all output.
Drag the source/transcript divider to resize. Transcript wraps; source scrolls horizontally.
PgUp/PgDn scroll the complete transcript; Ctrl-PgUp/PgDn scroll stacks. REPL Up/Down recalls editable history.
Monitored execution stops after 100000 instructions; adjust ed-watch-budget to change it.
" type ;

\ Execute an editor command; Firth REPL text continues through the native compiler.
: ed-ex ( a n -- )
    {: | first :}
    ed-args-n ! ed-args-a ! ed-arg ed-command-n ! ed-command-a !
    s" help" ed-is if ed-help exit then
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
    s" b" ed-is if ed-named @ >code break-at exit then
    s" bc" ed-is if ed-named @ >code unbreak-at exit then
    s" clear" ed-is if unbreak-all exit then
    s" data" ed-is if ed-number 'DATA @d + dup 1 ed-data? 0= s" outside allocated data space" ?err ed-memory ! exit then
    s" watch" ed-is if ed-number 'DATA @d + ed-number ed-watch drop exit then
    s" unwatch" ed-is if ed-number ed-unwatch exit then
    s" eval" ed-is if ed-eval-document exit then
    s" replay" ed-is if
        ed-number to first ed-arg dup if number? 0= s" invalid last history id" ?err else 2drop first then
        first swap ed-replay-range exit
    then
    s" history-write" ed-is if ed-arg ed-history-write exit then
    s" log-write" ed-is if ed-arg ed-transcript-write exit then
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
        ed-line-length @ 255 min dup ed-search c! ed-line ed-search 1+ rot move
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
    wheel if
        mx my ed-history-box ed-inside if
            ed-log-scroll @ wheel 3 * + 0 max ed-log-scroll !
        else mx my ed-calls-box ed-inside if
            ed-call-scroll @ wheel 3 * - 0 max ed-call-scroll !
        else mx my ed-memory-box ed-inside if
            ed-memory @ wheel 24 * - ed-memory !
        else mx my ed-break-box ed-inside if
            ed-break-scroll @ wheel 3 * - 0 max ed-break-scroll !
        else mx my ed-source-box ed-inside if
            wheel abs 3 * 0 do wheel 0> if ed-up else ed-down then loop
        else
            mx my ed-data-box ed-inside mx my ed-return-box ed-inside or if
                ed-stack-scroll @ wheel 3 * + 0 max ed-stack-scroll !
            then
        then then then then then
    then
    MOUSE_BUTTON_LEFT IsMouseButtonDown 0= if 0 ed-dragging ! then
    ed-dragging @ if
        ed-width @ 2600 >= if mx 12 - 100 * ed-side-x @ 24 - / else my 12 - 100 * ed-height @ 60 - / then
        20 max 80 min ed-source-share ! exit
    then
    MOUSE_BUTTON_LEFT IsMouseButtonPressed if
        0 ed-yield-pending !
        mx my ed-divider? if 1 ed-dragging ! exit then
        mx my ed-repl-box ed-inside if ed-focus-repl exit then
        mx my ed-mode-box ed-inside if 0 ed-focus ! exit then
        mx my ed-source-box ed-inside my ed-source-box 8 + @ 28 + >= and if
            0 ed-focus ! ed-top @ to p my ed-source-box 8 + @ - 28 - 20 / 0 do
                p ed-eol dup ed-length @ < if 1+ then to p
            loop
            mx ed-source-box @ - 68 - 10 / 0 max ed-source-left @ + to target
            0 to col p ed-eol to finish
            begin p finish < col target < and while
                ed-buffer p + c@ 9 = if col 4 + -4 and to col else col 1+ to col then p 1+ to p
            repeat p ed-cursor !
        then
    then ;

\ Handle navigation and text events without borrowing the program's floating stack.
: ed-input ( -- )
    {: | ctrl :}
    ed-evaluating @ ed-eval-finishing @ or trapped? 0<> ed-eval-trapped @ = and
    ed-yield-pending @ 0= and if exit then
    ed-mouse
    KEY_F5 IsKeyPressed if s" ed-continue" ed-queue then
    KEY_F6 IsKeyPressed if ed-compile-failed s" ed-abort" ed-queue then
    KEY_F10 IsKeyPressed if s" ed-step" ed-queue then
    KEY_F9 IsKeyPressed if
        ed-entry @ if
            ed-panel ed-format ed-entry @ @ >code .
            0 ed-prefix ! 16 0 do breakpoint-table i 16 * + @ ed-entry @ @ >code = if 1 ed-prefix ! then loop
            ed-prefix @ if s" unbreak-at" else s" break-at" then type
            ed-formatted ed-queue 0 ed-prefix !
        else s" select a word with :word name first" ed-message then
    then
    KEY_PAGE_UP IsKeyPressed if KEY_LEFT_CONTROL IsKeyDown if 3 ed-stack-scroll +! else 10 ed-log-scroll +! then then
    KEY_PAGE_DOWN IsKeyPressed if KEY_LEFT_CONTROL IsKeyDown if ed-stack-scroll @ 3 - 0 max ed-stack-scroll ! else ed-log-scroll @ 10 - 0 max ed-log-scroll ! then then
    KEY_TAB IsKeyPressed if ed-mode @ 1 = if 9 io-byte c! io-byte 1 ed-insert else ed-focus @ if 0 ed-focus ! else ed-focus-repl then then then
    KEY_ESCAPE IsKeyPressed if 0 ed-mode ! 0 ed-focus ! 0 ed-prefix ! 0 ed-count ! then
    KEY_LEFT_CONTROL IsKeyDown KEY_RIGHT_CONTROL IsKeyDown or to ctrl
    ctrl KEY_R IsKeyPressed and if ed-redo-edit then
    ctrl KEY_U IsKeyPressed and if 0 ed-line-length ! 0 ed-line-cursor ! then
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
    ed-scheduler-off ed-eval-discard
    input-fd ed-original-input @ <> input-fd 0<> and if ed-stream-end then
    0 ed-evaluating ! 0 ed-replay !
    ed-texture UnloadTexture CloseWindow 0 ed-opened !
    0 to cli-reader 0 to cli-writer 0 to debug-filter cli-init ;

\ Wait for input while rendering every panel; native refill owns command execution.
: ed-read ( saved-tos -- n )
    0 ed-runtime-active ! drop 0 ed-ready !
    trapped? ed-yield-pending @ 0= and if
        trap-registers 128 + @ ed-last-stop @ <> if
            trap-registers 128 + @ dup ed-last-stop !
            ed-dirty? 0= if ed-nearest ?dup if dup ed-browse ed-call-map then else drop then
            ed-watch-hit @ if ed-watches ed-watch-hit @ 1- 288 * + @ ed-memory ! then
        then
    then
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

