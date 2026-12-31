\ Count debugger model assertions.
variable db-checks

\ Fail with the assertion number rather than a silent image exit.
: db-ok 1 db-checks +! 0= if 0 to cli-writer s" FAILED debugger check " type db-checks @ . cr 1 sys_exit, then ;

\ Ordinary data field for ownership and watch tests.
variable db-value

\ A native VALUE getter has a data-field target too.
42 value db-setting

\ A live pointer into a named cell.
variable db-pointer

\ A direct callee that follows data pointers.
: db-leaf db-pointer @ @ drop ;

\ Graph root with a real direct call.
: db-root db-leaf ;

\ Recognize data stubs, follow pointers, and toggle watches without changing bytes.
: db-model
    {: | first index field :}
    s" db-value" dev-find ed-entry-data db-value = db-ok
s" db-setting" dev-find ed-entry-data @ 42 = db-ok
    db-value to field s" db-value" dev-find ed-break-set
    s" db-value" dev-find ed-entry-data field = db-ok
    s" db-value" dev-find ed-break-clear
    s" db-root" dev-find ed-entry-data 0= db-ok
    db-value ed-data-owner s" db-value" dev-find = db-ok
    123 db-value ! db-value db-pointer !
    db-pointer ed-data-go ed-memory @ db-pointer = db-ok
    db-pointer ed-data-follow ed-memory @ db-value = db-ok
    ed-data-back ed-memory @ db-pointer = db-ok
    db-value 0 ed-data-watch db-value ed-watch-at 0= db-ok
    db-value 0 ed-data-watch ed-watches 16 + @ 0= db-ok
    db-value 0 ed-data-watch ed-watches 16 + @ 1 = db-ok
    db-value ed-data-mode ed-watch-access @ 2 = db-ok
    db-value ed-data-mode ed-watch-access @ 4 = db-ok
    db-value ed-data-mode ed-watch-access @ 6 = db-ok
    db-value ed-data-mode ed-watch-access @ 1 = db-ok
    db-value -1 ed-data-watch db-value ed-watch-at -1 = db-ok
    s" db-root" dev-find ed-break-set
    s" db-root" dev-find @ >code ed-break-armed? db-ok
    s" db-root" dev-find ed-break-toggle
    s" db-root" dev-find @ >code ed-break-find 16 + @ 0= db-ok
    s" db-root" dev-find ed-break-toggle
    s" db-root" dev-find @ >code ed-break-armed? db-ok
    s" db-root" dev-find ed-break-clear
    s" db-root" dev-find @ >code ed-break-find 0= db-ok
    s" db-root" dev-find ed-graph-build
    ed-graph-count @ 2 >= db-ok ed-graph-edge-count @ 1 >= db-ok
    s" db-leaf" dev-find ed-graph-open
    db-pointer 1 3 ed-graph-node 0< 0= db-ok
    ed-graph-count @ to first
    db-pointer 1 3 ed-graph-node drop ed-graph-count @ first = db-ok
    db-value 1 3 ed-graph-node to index
    0 to first ed-graph-edge-count @ 0 ?do
        ed-graph-edges i 16 * + 8 + @ index = if 1 to first then
    loop first db-ok
    ed-graph-back ed-graph-root @ s" db-root" dev-find = db-ok
    0 ed-graph-active !
    1600 1100 ed-layout ed-system-source
    s" db-root" dev-find ed-current-definition dup ed-top ! ed-cursor !
    ed-source-box @ 10 + ed-source-box 8 + @ 30 + 0 ed-debug-click db-ok
    ed-break-sync ed-cursor @ ed-break-line dup 0<> db-ok 16 + @ 1 = db-ok
    ed-source-box @ 10 + ed-source-box 8 + @ 30 + 0 ed-debug-click db-ok
    ed-break-sync ed-cursor @ ed-break-line 16 + @ 0= db-ok
    ed-source-box @ 10 + ed-source-box 8 + @ 30 + -1 ed-debug-click db-ok
    ed-break-sync ed-cursor @ ed-break-line 0= db-ok
    db-pointer ed-data-go
    ed-memory-box @ 10 + ed-memory-box 8 + @ 50 + 0 ed-debug-click db-ok
    db-pointer ed-watch-at 0= db-ok
    ed-memory-box @ 180 + ed-memory-box 8 + @ 10 + 0 ed-debug-click db-ok
    ed-watch-access @ 2 = db-ok
    ed-memory-box @ 120 + ed-memory-box 8 + @ 10 + 0 ed-debug-click db-ok
    ed-memory @ db-value = db-ok ed-data-back ed-memory @ db-pointer = db-ok
    ed-memory-box @ 10 + ed-memory-box 8 + @ 50 + -1 ed-debug-click db-ok
    db-pointer ed-watch-at -1 = db-ok
    s" db-root" dev-find ed-entry !
    ed-calls-box @ 10 + ed-calls-box 8 + @ 10 + 0 ed-debug-click db-ok
    ed-graph-active @ db-ok
    ed-source-box @ 10 + ed-source-box 8 + @ 10 + 0 ed-debug-click db-ok
    ed-graph-active @ 0= db-ok
    ;

['] ed-output to cli-writer db-model 0 to cli-writer

\ Retain an enabled source breakpoint across a live recompilation of its word.
s" db-root" dev-find ed-break-set

\ Recompiling an unchanged definition still emits a new native address.
: db-root db-leaf ;

ed-break-sync s" db-root" dev-find @ >code ed-break-find dup 0<> db-ok 16 + @ 1 = db-ok

s" db-root" dev-find ed-break-clear

s" debugger controls passed" type cr bye

