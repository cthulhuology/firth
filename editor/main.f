\ Native reader entry and editor lifecycle.

\ Bound automatic pauses to application code beyond the editor/compiler implementation.
: ed-runtime-anchor ;

\ Retain its rebased token across native package rebuilds.
s" ed-runtime-anchor" image-xt constant ed-runtime-floor

\ Locate the saved register array relative to runtime data.
ed-registers 'DATA @d - constant ed-register-offset

\ Locate the saved x87 environment relative to runtime data.
ed-floating 'DATA @d - constant ed-float-offset

\ Preserve the user context before running the graphical reader.
def ed-accept
    rdx push, rdx 'DATA [r13] mov, rdx ed-register-offset #add,
    0 [rdx] r8 mov,
    8 [rdx] r9 mov,
    16 [rdx] r10 mov,
    24 [rdx] r11 mov,
    32 [rdx] r12 mov,
    40 [rdx] r13 mov,
    48 [rdx] r14 mov,
    56 [rdx] r15 mov,
    64 [rdx] rdi mov,
    72 [rdx] rsi mov,
    80 [rdx] rbp mov,
    88 [rdx] rbx mov,
    104 [rdx] rax mov, 112 [rdx] rcx mov,
    rcx 0 [rsp] mov, 96 [rdx] rcx mov,
    rcx 8 [rsp] lea, 120 [rdx] rcx mov,
    rcx 8 [rsp] mov, 128 [rdx] rcx mov, rdx pop,
    rcx 'DATA [r13] mov, rcx ed-float-offset #add, 0 [rcx] fnsave,
    rcx rcx xor, rdx 'DATA [r13] mov, rdx ed-active-offset #add, 0 [rdx] rcx mov,
    offset ed-read #call,
    rdx 'DATA [r13] mov, rdx ed-active-offset #add, rcx 1 #mov, 0 [rdx] rcx mov,
    rcx 'DATA [r13] mov, rcx ed-float-offset #add, 0 [rcx] frstor, ret,

\ Preserve a full user floating stack while initializing the Slug atlas.
create ed-start-floating 112 allot

\ Address the initialization environment from native code.
ed-start-floating 'DATA @d - constant ed-start-float-offset

\ Initialize the window with an empty floating workspace.
: (editor-font) ( a n -- )
    ed-opened @ s" editor is already open" ?err
    4 SetTraceLogLevel 4 SetConfigFlags
    1600 1100 z" Firth - editor and debugger" InitWindow
    IsWindowReady 0= s" cannot open editor window" ?err
    1400 1000 SetWindowMinSize 0 SetExitKey 30 SetTargetFPS
    ['] ed-font catch dup if
        drop-font CloseWindow throw
    then drop
    ['] ed-fork-window-release ed-fork-release ! ['] ed-fork-window-restore ed-fork-restore !
    ed-runtime-floor code-origin + ed-code-floor ! ed-scheduler-on
    input-fd ed-original-input !
    0 ed-quitting ! 0 ed-frames ! 1 ed-focus ! 1 ed-opened !
    'DATA @d ed-memory ! 100000 ed-watch-budget !
    ['] ed-accept to cli-reader ['] ed-output to cli-writer
    ['] ed-debug-filter to debug-filter cli-init
    ed-length @ 0= if s" main" dev-find dup ed-browse ed-call-map then
    s" Editor ready." ed-message ;

\ Catch initialization errors so the native wrapper can restore all eight x87 registers.
: ed-start-window ( a n -- error ) ['] (editor-font) catch ;

\ Open the editor with an explicit font, preserving the caller's complete x87 state.
def editor-font
    rcx 'DATA [r13] mov, rcx ed-start-float-offset #add, 0 [rcx] fnsave,
    offset ed-start-window #call,
    rcx 'DATA [r13] mov, rcx ed-start-float-offset #add, 0 [rcx] frstor,
    offset throw #jmp,

\ Open the native editor using the system's DejaVu Sans Mono font.
: editor ( -- )
    s" /usr/share/fonts/TTF/DejaVuSansMono.ttf" >path FileExists if
        s" /usr/share/fonts/TTF/DejaVuSansMono.ttf" editor-font exit
    then
    s" /usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf" editor-font ;

\ Retain the terminal definition browser across native image rebuilds.
s" locate" image-xt constant ed-terminal-locate

\ Retain the terminal reference listing across native image rebuilds.
s" where" image-xt constant ed-terminal-where

\ Catch navigation errors and discard only the argument restored by catch.
: ed-navigation-one ( argument xt -- )
    catch dup if >r drop r> then ed-caught ;

\ Route locate into the source panel without unwinding the native input loop.
: locate ( "name" -- )
    ed-opened @ if dev-word ['] ed-locate ed-navigation-one else ed-terminal-locate execute then ; immediate

\ Route where into navigable references and keep errors inside the editor.
: where ( "name" -- )
    ed-opened @ if dev-word ['] ed-where ed-navigation-one else ed-terminal-where execute then ; immediate

\ Advance to the next indexed source reference.
: ed-where-next ( -- ) 1 ed-reference-step ;

\ Return to the previous indexed source reference.
: ed-where-prev ( -- ) -1 ed-reference-step ;

\ Keep missing or stale reference errors within the graphical or terminal REPL.
: where-next ( -- ) ['] ed-where-next catch ed-caught ;

\ Keep reverse-navigation errors within the graphical or terminal REPL.
: where-prev ( -- ) ['] ed-where-prev catch ed-caught ;

\ Navigate to a one-based line without allowing invalid input to exit the window.
: goto-line ( line -- ) ['] ed-goto-line ed-navigation-one ;

\ Release the editor before exiting, including when bye is evaluated at a debug stop.
: ed-shutdown ( -- )
    0 ed-runtime-active ! ed-jobs-close ed-opened @ if ed-close then ;

\ Exit the editor image through its normal window and runtime cleanup.
: bye ( -- ) ed-fork-child @ if 0 ed-fork-exit then ed-shutdown 0 sys_exit, ;

\ Mark the most recently declared data word volatile, independently of code immediacy.
: data-volatile ( -- )
    dev-flush ed-data-latest dup 0= s" no named data allocation to mark" ?err ed-data-mark-volatile ; immediate

\ Session documents, heap pointers, GPU handles, and journals never enter saved images.
editor-data-start >dfa here over - volatile
