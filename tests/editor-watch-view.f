\ Count live-watch display regressions without using the interrupted program's stack.
variable wv-checks

\ Report a numbered failure outside the UI output sink.
: wv-ok ( flag -- )
    1 wv-checks +! 0= if 0 to cli-writer s" live watch regression " type wv-checks @ . cr 1 sys_exit, then ;

\ A monitored scalar whose display must change between paints.
variable wv-counter

\ A monitored region using the heap-backed detection snapshot.
create wv-buffer 1024 allot

\ An invalid display range must produce a diagnostic instead of reading code memory.
create wv-invalid 288 allot

\ Search the captured watch list without reading beyond its formatted extent.
: wv-text? ( address bytes -- flag )
    {: address bytes :} ed-sink-length @ bytes < if 0 exit then
    ed-sink-length @ bytes - 1+ 0 ?do
        ed-panel i + bytes address bytes compare 0= if -1 unloop exit then
    loop 0 ;

\ Repaint watch text using the same formatter as the actual watchpoint panel.
: wv-paint ( -- ) ed-panel ed-format ed-debug-controls ed-formatted 2drop ;

\ Live scalar values update in all modes without consuming change snapshots or hit metadata.
: wv-values
    {: | before slot :} depth to before
    41 wv-counter ! wv-counter cell ed-watch 0= wv-ok ed-watches to slot
    7 ed-watch-access 8 + ! 9 ed-watch-access 16 + ! 5 ed-watch-hit !
    wv-paint s" now: 41" wv-text? wv-ok s" 2900000000000000" wv-text? wv-ok
    42 wv-counter ! wv-paint s" now: 42" wv-text? wv-ok
    slot ed-watch-snapshot @ 41 = wv-ok ed-watch-hit @ 5 = wv-ok
    ed-watch-access 8 + @ 7 = wv-ok ed-watch-access 16 + @ 9 = wv-ok
    ed-watch-check wv-ok ed-watch-hit @ 1 = wv-ok
    2 0 ed-watch-mode! 43 wv-counter ! wv-paint s" now: 43" wv-text? wv-ok s" READ" wv-text? wv-ok
    0 ed-watch-toggle -17 wv-counter ! wv-paint s" now: -17" wv-text? wv-ok
    ed-watches 16 + @ 0= wv-ok ed-watch-access 8 + @ 7 = wv-ok
    0 ed-unwatch 0 ed-watch-hit ! depth before = wv-ok ;

\ Buffers show live raw bytes and ASCII while retaining their full change-detection baseline.
: wv-regions
    {: | before :} depth to before
    s" Hello!" wv-buffer swap move 0 wv-buffer 6 + c! 255 wv-buffer 7 + c!
    wv-buffer 1024 ed-watch 0= wv-ok wv-paint
    s" now: 1024 bytes" wv-text? wv-ok s" 48656c6c6f2100ff" wv-text? wv-ok s" |Hello!..|..." wv-text? wv-ok
    89 wv-buffer c! wv-paint s" 59656c6c6f2100ff" wv-text? wv-ok s" |Yello!..|..." wv-text? wv-ok
    ed-watches ed-watch-snapshot c@ 72 = wv-ok ed-watch-check wv-ok 0 ed-unwatch
    code-origin wv-invalid ! cell wv-invalid 8 + !
    ed-panel ed-format wv-invalid ed-watch-current-text ed-formatted 2drop
    s" unavailable" wv-text? wv-ok
    depth before = wv-ok ;

\ All sixteen watch entries retain correct row mapping after adding live content rows.
: wv-list
    {: | before :} depth to before
    16 0 do wv-counter cell ed-watch i = wv-ok loop wv-paint
    ed-debug-row-count @ 66 = wv-ok
    ed-debug-rows 62 16 * + dup @ 15 = wv-ok 8 + @ 2 = wv-ok
    1600 1100 ed-layout 60 ed-break-scroll !
    ed-break-box @ 20 + ed-break-box 8 + @ 68 + 0 ed-debug-click wv-ok
    ed-watches 15 288 * + 16 + @ 0= wv-ok
    16 0 do i ed-unwatch loop 0 ed-break-scroll ! depth before = wv-ok ;

['] ed-output to cli-writer wv-values wv-regions wv-list 0 to cli-writer

s" live watches passed" type cr bye

