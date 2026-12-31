\ Count named-data checks independently of editor layout tests.
variable dd-checks

\ Identify a failing named-data invariant without sending it through the UI sink.
: dd-ok ( flag -- )
    1 dd-checks +! 0= if 0 to cli-writer s" data dictionary regression " type dd-checks @ . cr 1 sys_exit, then ;

\ Buffer long enough to require a heap-backed watch snapshot.
create dd-buffer 1024 allot

\ A value is a named data cell even though executing its getter returns contents.
42 value dd-setting

\ A short allocation must not claim following unnamed data.
create dd-short 3 allot

\ Keep an intentionally unnamed region between named allocations.
11 allot

\ Bound the unnamed gap after the short allocation.
variable dd-after-gap

\ Nonliteral layout can still receive an inferred named extent.
create dd-inferred
    16 allot

\ Bound the inferred allocation.
variable dd-after-inferred

\ Exercise data-entry flags using the same postfix style as code immediacy.
create dd-flagged 32 allot data-volatile

\ Keep ordinary data for saved-image checks.
77 value dd-ordinary

\ Retain the address of a data word before code shadows its spelling.
create dd-shadow 16 allot

\ Preserve the original allocation address without executing its later replacement.
dd-shadow constant dd-shadow-address

\ Code-name shadowing must not hide an entry in the independent data dictionary.
: dd-shadow 99 ;

\ Track accidental execution while names are resolved.
variable dd-effects

\ Ordinary pointer-returning words must not be executed to infer allocations.
: dd-side-effect 1 dd-effects +! dd-buffer ;

\ Reject a prefix watch extending past the named allocation.
: dd-bad-size s" watch dd-buffer 1025" ed-ex ;

\ Reject a missing data name without changing the viewport.
: dd-bad-name s" data no-such-data-allocation" ed-ex ;

\ Exercise independent name lookup, region boundaries, labels, and whole-allocation watches.
: dd-model ( -- )
    {: | record count starting :}
    depth to starting ed-data-refresh depth starting = dd-ok ed-data-count @ 100 > dd-ok
    s" shell-cmd" ed-data-find dup 0<> dd-ok
    dup 16 + @ 1024 = dd-ok 8 + @ >dfa shell-cmd = dd-ok
    shell-cmd 1000 + ed-data-owner s" shell-cmd" dev-find = dd-ok
    s" dd-setting" ed-data-find dup 16 + @ cell = dd-ok 8 + @ >dfa @ 42 = dd-ok
    dd-short 2 + ed-data-owner s" dd-short" dev-find = dd-ok
    dd-short 3 + ed-data-owner 0= dd-ok
    s" dd-inferred" ed-data-find dup 16 + @ 16 = dd-ok 24 + @ 1 and 0= dd-ok
    s" dd-flagged" ed-data-find 24 + @ 3 = dd-ok dd-flagged ed-volatile? dd-ok
    s" dd-shadow" ed-data-find 8 + @ >dfa dd-shadow-address = dd-ok
    s" dd-side-effect" ed-data-find 0= dd-ok dd-effects @ 0= dd-ok
    s" data shell-cmd" ed-ex ed-memory @ shell-cmd = dd-ok
    s" watch dd-buffer" ed-ex ed-memory @ dd-buffer = dd-ok
    ed-watches @ dd-buffer = dd-ok ed-watches 8 + @ 1024 = dd-ok
    ed-watch-snapshots @ 0<> dd-ok ed-watch-check 0= dd-ok
    91 dd-buffer 1000 + c! ed-watch-check dd-ok ed-watch-hit @ 1 = dd-ok
    ed-watch-display ed-memory @ dd-buffer 1000 + = dd-ok
    0 ed-watch-toggle 92 dd-buffer 1001 + c! ed-watch-check 0= dd-ok
    0 ed-watch-toggle ed-watch-check 0= dd-ok
    93 dd-buffer 1002 + c! ed-watch-check dd-ok
    s" unwatch dd-buffer" ed-ex ed-watches @ 0= dd-ok ed-watch-snapshots @ 0= dd-ok
    s" watch dd-buffer 16" ed-ex ed-watches 8 + @ 16 = dd-ok ed-watch-snapshots @ 0= dd-ok
    s" unwatch dd-buffer" ed-ex
    ['] dd-bad-size catch -2 = dd-ok ed-watches @ 0= dd-ok
    ['] dd-bad-name catch -2 = dd-ok
    s" volatile dd-buffer" ed-ex dd-buffer ed-volatile? dd-ok
    s" dd-buffer" ed-data-find 24 + @ 2 and 0<> dd-ok
    s" dd-buffer" ed-data-browse ed-data-list-active @ dd-ok
    0 ed-data-list-entry dup @ s" dd-buffer" dev-find = dd-ok 16 + @ 1024 = dd-ok
    ed-data-match-count 1 = dd-ok
    1600 1100 ed-layout
    ed-memory-box @ 10 + ed-memory-box 8 + @ 30 + 0 ed-debug-click dd-ok
    ed-memory @ dd-buffer = dd-ok ed-data-list-active @ 0= dd-ok
    s" dd-buffer" ed-data-browse
    ['] ed-output to cli-writer
    ed-memory-box @ 10 + ed-memory-box 8 + @ 30 + -1 ed-debug-click 0 to cli-writer dd-ok
    ed-entry @ s" dd-buffer" dev-find = dd-ok
    0 ed-data-list-active !
    s" data-source shell-cmd" ['] ed-output to cli-writer ed-ex 0 to cli-writer
    ed-entry @ s" shell-cmd" dev-find = dd-ok
    ed-data-count @ to count ed-data-refresh ed-data-count @ count = dd-ok
    depth starting = dd-ok s" named data dictionary passed" type cr ;

\ Save volatile buffer bytes as zeros while preserving ordinary values and their data names.
: dd-save ( address length -- )
    123 dd-buffer 1000 + c! save ;

dd-model

\ New declarations invalidate the index and retain volatile metadata after a live refresh.
create dd-later 17 allot data-volatile

s" dd-later" ed-data-find dup 16 + @ 17 = dd-ok 24 + @ 3 = dd-ok

