\ Track the numbered model regression.
variable et-number

\ Require a model invariant and identify any failed assertion.
: et-ok ( flag -- )
    1 et-number +! 0= if s" editor regression " type et-number @ . cr 1 sys_exit, then ;

\ Keep ordinary watched data outside the editor's volatile session range.
variable et-data

\ Retain a two-line document with exact newlines.
create et-original 97 c, 98 c, 99 c, 10 c, 120 c, 121 c, 122 c, 10 c,

\ Search a counted byte span without host helpers.
: et-contains ( a n b m -- flag )
    {: a n b m :} n m < if 0 exit then
    n m - 1+ 0 do a i + m b m compare 0= if -1 unloop exit then loop 0 ;

\ Exercise document groups, motions, search, and exact replay records.
: et-model ( -- )
    et-original 8 ed-text
    2 ed-cursor ! ed-checkpoint s" QQ" ed-insert
    ed-buffer 5 s" abQQc" compare 0= et-ok
    ed-dirty? et-ok ed-cursor @ 4 = et-ok
    ed-undo-edit ed-buffer 3 s" abc" compare 0= et-ok
    ed-cursor @ 2 = et-ok ed-dirty? 0= et-ok
    ed-redo-edit ed-buffer 5 s" abQQc" compare 0= et-ok
    ed-undo-edit ed-checkpoint s" Z" ed-insert
    ed-redo @ 0= et-ok
    et-original 8 ed-text
    2 ed-cursor ! ed-down ed-cursor @ 6 = et-ok ed-up ed-cursor @ 2 = et-ok
    ed-yank-line ed-yanked @ 4 = et-ok
    100 ed-normal-key 100 ed-normal-key ed-buffer 4 et-original 4 + 4 compare 0= et-ok
    ed-undo-edit ed-length @ 8 = et-ok
    s" xyz" dup ed-search c! ed-search 1+ swap move 0 ed-cursor !
    1 ed-find et-ok ed-cursor @ 4 = et-ok
    -1 ed-find et-ok ed-cursor @ 4 = et-ok
    ed-checkpoint 0 4194304 ed-delete ed-length @ 0= et-ok
    ed-up ed-down ed-word-next ed-word-prev ed-cursor @ 0= et-ok
    ed-undo-edit ed-length @ 8 = et-ok
    s" 11 22 +" ed-record s" 33 ." ed-record
    ed-history-count @ 2 = et-ok
    1 ed-record-find 56 + 7 s" 11 22 +" compare 0= et-ok
    -1 ed-recall ed-line 4 s" 33 ." compare 0= et-ok
    -1 ed-recall ed-line 7 s" 11 22 +" compare 0= et-ok
    1 2 ed-replay-range ed-replay @ 16 + @ 1 = et-ok
    ed-replay-next ed-pending ed-ready @ 1- s" 11 22 +" compare 0= et-ok
    ed-replay-next ed-pending ed-ready @ 1- s" 33 ." compare 0= et-ok
    ed-replay @ 0= et-ok
    55 et-data ! et-data cell ed-watch 0= et-ok
    ed-watch-check 0= et-ok 56 et-data ! ed-watch-check et-ok
    ed-watch-hit @ 1 = et-ok ed-watch-check 0= et-ok
    0 ed-unwatch ed-watches @ 0= et-ok
    ed-buffer ed-volatile? et-ok et-data ed-volatile? 0= et-ok
    et-data cell ed-data? et-ok code-origin cell ed-data? 0= et-ok
    ['] ed-output to cli-writer
    s" ed-undo-edit" dev-find dup ed-call-map
    ed-calls ed-calls-length @ s" ed-restore" et-contains et-ok
    ed-browse ed-length @ 0> et-ok ed-path c@ 0= et-ok
    0 to cli-writer 0 ed-sink ! 0 ed-evaluating ! 0 ed-replay ! ;

\ Reject watching code rather than allocated data.
: et-bad-watch code-origin cell ed-watch drop ;

\ Reject a watch extending beyond the allocated data frontier.
: et-big-watch et-data >DATA @d ed-watch drop ;

\ Reject replay of a nonexistent command identifier.
: et-bad-replay 999999 ed-replay-one ;

\ Reject a document line that the native reader cannot accept.
: et-long-line ed-eval-document ;

\ Exercise longer journals, line editing, resource bounds, and diagnostic recovery.
: et-more ( -- )
    s" " ed-text
    50 0 do ed-checkpoint 65 io-byte c! io-byte 1 ed-insert loop
    ed-length @ 50 = et-ok
    50 0 do ed-undo-edit loop ed-length @ 0= et-ok ed-dirty? 0= et-ok
    50 0 do ed-redo-edit loop ed-length @ 50 = et-ok
    ['] et-bad-watch catch -2 = et-ok ['] et-big-watch catch -2 = et-ok
    ['] et-bad-replay catch -2 = et-ok
    0 ed-line-length ! 0 ed-line-cursor !
    97 ed-line-insert 98 ed-line-insert 99 ed-line-insert
    1 ed-line-cursor ! 88 ed-line-insert ed-line 4 s" aXbc" compare 0= et-ok
    ed-line-backspace ed-line 3 s" abc" compare 0= et-ok
    ed-line-cursor @ 1 = et-ok
    s" " ed-text ed-buffer 300 65 fill 300 ed-length !
    ['] et-long-line catch -2 = et-ok ed-evaluating @ 0= et-ok
    et-original 8 ed-text ed-eval-document
    ed-eval-next ed-pending ed-ready @ 1- s" abc" compare 0= et-ok
    ed-eval-next ed-pending ed-ready @ 1- s" xyz" compare 0= et-ok
    ed-eval-next ed-ready @ 1 = et-ok ed-evaluating @ 0= et-ok
    1 ed-evaluating ! ed-history @ ed-replay ! s" diagnostic" 2 ed-output
    ed-evaluating @ 0= et-ok ed-replay @ 0= et-ok
    0 ed-log-length ! ed-buffer 70000 90 fill ed-buffer 70000 ed-log+
    ed-log-length @ 70000 = et-ok ed-log @ 69999 + c@ 90 = et-ok
    1 unsigned-text s" 1" compare 0= et-ok
    s" Hello" ed-message ed-status ed-counted s" Hello" compare 0= et-ok
    'DATA @d 0 ed-data? 0= et-ok
    16 0 do et-data 1 ed-watch i = et-ok loop
    16 0 do i ed-unwatch loop ed-watches @ 0= et-ok
    0 ed-log-length ! ;

\ Require a panel to remain inside the window and above the global status line.
: et-box ( rect -- )
    {: rect :}
    rect @ 12 >= et-ok rect 8 + @ 12 >= et-ok
    rect 16 + @ 0> et-ok rect 24 + @ 0> et-ok
    rect @ rect 16 + @ + ed-width @ 12 - <= et-ok
    rect 8 + @ rect 24 + @ + ed-height @ 40 - <= et-ok ;

\ Validate panel bounds at both desktop sizes without opening a graphical window.
: et-layout ( width height -- )
    ed-height ! ed-width ! ed-width @ ed-height @ ed-layout
    ed-source-box 8 + @ 12 = et-ok ed-register-box 8 + @ 12 = et-ok
    ed-source-box et-box ed-history-box et-box ed-register-box et-box
    ed-data-box et-box ed-return-box et-box ed-float-box et-box
    ed-memory-box et-box ed-calls-box et-box ed-break-box et-box
    ed-mode-box et-box ed-repl-box et-box
    ed-mode-box 24 + @ ed-repl-box 24 + @ = et-ok
    ed-mode-box @ ed-mode-box 8 + @ ed-source-box ed-inside et-ok
    ed-repl-box @ ed-repl-box 8 + @ ed-history-box ed-inside et-ok
    ed-repl-box @ ed-repl-box 16 + @ + ed-history-box @ ed-history-box 16 + @ + <= et-ok
    ed-mode-box 8 + @ ed-mode-box 24 + @ +
    ed-source-box 8 + @ ed-source-box 24 + @ + = et-ok ;

\ Check visual row boundaries, incremental output, resizing, and system navigation.
: et-display ( -- )
    s" alpha beta gamma" 10 ed-wrap-row 11 = swap 10 = and et-ok
    0 ed-log-length ! s" abc " ed-log+ 10 io-byte c! io-byte 1 ed-log+
    ed-log @ ed-log-length @ 3 ed-wrap-row ed-log-length @ = swap 3 = and et-ok
    s" abcdefghij" 4 ed-wrap-row 4 = swap 4 = and et-ok
    et-original 8 20 ed-wrap-row 4 = swap 3 = and et-ok
    et-original 3 + 1 20 ed-wrap-row 1 = swap 0= and et-ok
    0 ed-log-length ! s" alpha beta gamma" ed-log+ 10 ed-wrap-update
    ed-wrap-count @ 2 = et-ok
    ed-wrap-index @ @ 0= et-ok ed-wrap-index @ 8 + @ 10 = et-ok
    ed-wrap-index @ 16 + @ 11 = et-ok
    s"  delta" ed-log+ 10 ed-wrap-update ed-wrap-count @ 3 = et-ok
    30 ed-wrap-update ed-wrap-count @ 1 = et-ok
    0 ed-log-length ! 30 ed-wrap-update ed-wrap-count @ 0= et-ok
    5120 1440 et-layout
    ed-source-box 8 + @ ed-history-box 8 + @ = et-ok
    ed-mode-box 8 + @ ed-repl-box 8 + @ = et-ok
    ed-history-box 24 + @ 1200 > et-ok ed-register-box 16 + @ 320 < et-ok
    1600 1100 et-layout
    ed-source-box @ ed-history-box @ = et-ok ed-history-box 24 + @ 400 > et-ok
    1400 1000 et-layout
    20 ed-source-share ! 5120 1440 et-layout
    80 ed-source-share ! 1400 1000 et-layout 50 ed-source-share !
    s" main" dev-find dup ed-browse ed-entry @ = et-ok
    ed-system-buffer @ et-ok ed-length @ >SOURCE @d = et-ok
    ed-cursor @ ed-top @ = et-ok
    ed-buffer ed-length @ s" : selftest" et-contains et-ok
    ed-buffer ed-length @ s" : ed-source-view" et-contains et-ok
    ed-shutdown ed-opened @ 0= et-ok
    ['] ed-output to cli-writer s" bye" dev-find ed-call-map
    0 to cli-writer ed-calls ed-calls-length @ s" ed-shutdown" et-contains et-ok ;

\ Retain exact tokens, longer names, comments, and four quoted-string forms.
create en-source
    100 c, 117 c, 112 c, 32 c, 100 c, 117 c, 112 c, 101 c, 114 c, 32 c, 100 c, 117 c,
    112 c, 10 c, 92 c, 32 c, 100 c, 117 c, 112 c, 10 c, 40 c, 32 c, 100 c, 117 c,
    112 c, 32 c, 41 c, 32 c, 100 c, 117 c, 112 c, 10 c, 115 c, 34 c, 32 c, 100 c,
    117 c, 112 c, 34 c, 32 c, 122 c, 34 c, 32 c, 100 c, 117 c, 112 c, 34 c, 32 c,
    46 c, 34 c, 32 c, 100 c, 117 c, 112 c, 34 c, 32 c, 99 c, 34 c, 32 c, 100 c,
    117 c, 112 c, 34 c, 32 c, 100 c, 117 c, 112 c, 10 c,

\ Reject invalid line numbers without moving the current cursor.
: en-bad-line 99 ed-goto-line ;

\ Reject zero-based source line requests.
: en-zero-line 0 ed-goto-line ;

\ Refuse stale references before reading the cached offsets.
: en-stale-reference 1 ed-reference-step ;

\ Protect edited documents against definition navigation.
: en-dirty-locate s" main" dev-find ed-locate ;

\ Cover line commands, exact-token navigation, wrapping, and index invalidation.
: en-navigation ( -- )
    et-original 8 ed-text 2 ed-goto-line ed-cursor @ 4 = et-ok ed-top @ 4 = et-ok
    1 ed-goto-line ed-cursor @ 0= et-ok 3 ed-goto-line ed-cursor @ 8 = et-ok
    ['] en-bad-line catch -2 = et-ok ed-cursor @ 8 = et-ok
    ['] en-zero-line catch -2 = et-ok ed-cursor @ 8 = et-ok
    s" 2" ed-ex ed-cursor @ 4 = et-ok s" line 1" ed-ex ed-cursor @ 0= et-ok
    50 ed-normal-key 71 ed-normal-key ed-cursor @ 4 = et-ok ed-count @ 0= et-ok
    71 ed-normal-key ed-cursor @ 8 = et-ok
    en-source 68 ed-text s" dup" ed-reference-scan
    ed-reference-count @ 4 = et-ok ed-reference-valid? et-ok ed-cursor @ 0= et-ok
    ed-reference-width 3 = et-ok
    110 ed-normal-key ed-cursor @ 10 = et-ok ed-reference-index @ 1 = et-ok
    78 ed-normal-key ed-cursor @ 0= et-ok
    -1 ed-reference-step ed-reference-index @ 3 = et-ok
    ed-cursor @ 64 = et-ok
    s" next" ed-ex ed-cursor @ 0= et-ok
    s" prev" ed-ex ed-cursor @ 64 = et-ok
    ed-status ed-counted s" Reference 4/4: dup" compare 0= et-ok
    ed-checkpoint s" X" ed-insert ed-reference-valid? 0= et-ok
    ['] en-stale-reference catch -2 = et-ok
    ed-undo-edit ed-reference-valid? et-ok
    s" " ed-text ed-reference-valid? 0= et-ok
    ['] en-stale-reference catch -2 = et-ok
    s" " ed-text
    300 0 do s" dup " ed-buffer i 4 * + swap move loop 1200 ed-length !
    s" dup" ed-reference-scan ed-reference-count @ 300 = et-ok
    ed-reference-capacity @ 300 >= et-ok
    -1 ed-reference-step ed-cursor @ 1196 = et-ok 1 ed-reference-step ed-cursor @ 0= et-ok
    s" nowhere" ed-reference-scan ed-reference-count @ 0= et-ok ed-reference-active @ 0= et-ok
    s" keep" ed-text ed-checkpoint s" X" ed-insert
    ['] en-dirty-locate catch -2 = et-ok ed-buffer 5 s" Xkeep" compare 0= et-ok ed-dirty? et-ok
    ed-undo-edit
    ['] ed-output to cli-writer s" ed-goto-line" dev-find ed-locate 0 to cli-writer
    ed-buffer ed-cursor @ + 14 s" : ed-goto-line" compare 0= et-ok
    ed-top @ ed-cursor @ <= et-ok ed-entry @ s" ed-goto-line" dev-find = et-ok
    ['] ed-output to cli-writer s" ed-goto-line" dev-find ed-where 0 to cli-writer
    ed-reference-count @ 2 > et-ok
    ed-buffer ed-cursor @ + 12 s" ed-goto-line" compare 0= et-ok
    3 ed-prompt ed-reference-active @ 0= et-ok 0 ed-mode ! 0 ed-focus ! ;

\ Keep a string's embedded blank line inside its complete source unit.
create ea-multiline
    58 c, 32 c, 116 c, 101 c, 120 c, 116 c, 32 c, 115 c, 34 c, 32 c, 104 c, 101 c,
    108 c, 108 c, 111 c, 10 c, 10 c, 119 c, 111 c, 114 c, 108 c, 100 c, 34 c, 32 c,
    116 c, 121 c, 112 c, 101 c, 32 c, 59 c, 10 c, 10 c, 58 c, 32 c, 111 c, 116 c,
    104 c, 101 c, 114 c, 32 c, 55 c, 32 c, 59 c, 10 c, 10 c,

\ Source fixture retained byte for byte for automatic compilation checks.
create ea-system
    58 c, 32 c, 107 c, 101 c, 101 c, 112 c, 32 c, 49 c, 32 c, 59 c, 10 c, 10 c,
    58 c, 32 c, 99 c, 104 c, 97 c, 110 c, 103 c, 101 c, 32 c, 50 c, 32 c, 59 c,
    10 c, 10 c, 58 c, 32 c, 116 c, 97 c, 105 c, 108 c, 32 c, 51 c, 32 c, 59 c,
    10 c, 10 c,

\ Source fixture retained byte for byte for automatic compilation checks.
create ea-startup
    115 c, 116 c, 97 c, 114 c, 116 c, 117 c, 112 c, 10 c,

\ Source fixture retained byte for byte for automatic compilation checks.
create ea-append
    10 c, 10 c, 58 c, 32 c, 97 c, 112 c, 112 c, 101 c, 110 c, 100 c, 101 c, 100 c,
    32 c, 56 c, 56 c, 32 c, 59 c, 10 c, 10 c,

\ Complete a model job after simulating the native reader's final blank line.
: ea-finish
    begin ed-evaluating @ while ed-eval-next repeat ed-eval-complete 0 ed-ready ! ;

\ Exercise the same transition used by Tab and clicking the transcript input.
: ea-switch 0 ed-focus ! ed-focus-repl ;

\ Reject an automatic job with an overlong line before executing any source.
: ea-long-job ea-switch ;

\ Check compiled revisions, immutable jobs, errors, and selective system updates.
: ea-model ( -- )
    ed-eval-discard s" : fresh-word 42 ;" ed-text
    ea-switch ed-evaluating @ et-ok ed-focus @ 0= et-ok
    ed-eval-job @ ed-eval-job-length @ s" : fresh-word 42 ;" compare 0= et-ok
    ea-finish ed-focus @ 1 = et-ok
    ed-compiled-document @ ed-document-id @ = et-ok
    ed-compiled-revision @ ed-revision @ = et-ok
    ea-switch ed-evaluating @ 0= et-ok ed-focus @ 1 = et-ok
    ed-checkpoint ed-length @ ed-cursor ! s"  " ed-insert
    ed-revision @ ed-saved ! ea-switch ed-evaluating @ et-ok
    ea-finish ed-dirty? 0= et-ok
    ed-checkpoint s" X" ed-insert ea-switch
    ['] ed-output to cli-writer s" compile diagnostic" 2 ed-output 0 to cli-writer
    ed-evaluating @ 0= et-ok ed-eval-finishing @ 0= et-ok
    ed-eval-failed @ et-ok ed-focus @ 0= et-ok
    ed-compiled-revision @ ed-revision @ <> et-ok
    ed-undo-edit ea-switch ed-evaluating @ 0= et-ok
    s" old" ed-text ea-switch
    ed-eval-job @ ed-eval-job-length @ s" old" compare 0= et-ok
    ed-checkpoint ed-length @ ed-cursor ! s" new" ed-insert
    ed-eval-job @ ed-eval-job-length @ s" old" compare 0= et-ok
    ea-finish ed-compiled-revision @ ed-revision @ <> et-ok
    ea-switch ed-evaluating @ et-ok ea-finish
    s" " ed-text ed-buffer 300 65 fill 300 ed-length !
    ['] ea-long-job catch -2 = et-ok ed-evaluating @ 0= et-ok
    ed-focus @ 0= et-ok ed-eval-source @ 0= et-ok ed-eval-job @ 0= et-ok
    ea-system 38 ed-text 1 ed-system-buffer ! ed-mark-live
    ea-switch ed-evaluating @ 0= et-ok
    ed-checkpoint 7 1 ed-delete s" 9" ed-insert
    ea-switch ed-evaluating @ et-ok
    ed-eval-job @ ed-eval-job-length @ s" : keep 9 ;" et-contains et-ok
    ed-eval-job @ ed-eval-job-length @ s" : change" et-contains 0= et-ok
    ed-eval-job @ ed-eval-job-length @ s" : tail" et-contains 0= et-ok
    ea-finish
    ed-undo-edit ea-switch ed-evaluating @ et-ok
    ed-eval-job @ ed-eval-job-length @ s" : keep 1 ;" et-contains et-ok ea-finish
    ea-startup 8 ed-text 1 ed-system-buffer ! ed-mark-live
    ed-checkpoint ed-length @ ed-cursor ! s" : appended 77 ;" ed-insert ea-switch
    ed-eval-job @ ed-eval-job-length @ s" : appended 77 ;" et-contains et-ok
    ed-eval-job @ ed-eval-job-length @ s" startup" et-contains 0= et-ok ea-finish
    ea-startup 8 ed-text 1 ed-system-buffer ! ed-mark-live
    ed-checkpoint ed-length @ ed-cursor ! ea-append 19 ed-insert ea-switch
    ed-eval-job @ ed-eval-job-length @ s" startup" et-contains 0= et-ok
    ed-eval-job @ ed-eval-job-length @ s" : appended 88 ;" et-contains et-ok ea-finish
    ea-system 38 ed-text 1 ed-system-buffer ! ed-mark-live
    ed-checkpoint 7 1 ed-delete s" 9" ed-insert
    33 1 ed-delete s" 4" ed-insert ea-switch
    ed-eval-job @ ed-eval-job-length @ s" : keep 9 ;" et-contains et-ok
    ed-eval-job @ ed-eval-job-length @ s" : tail 4 ;" et-contains et-ok
    ed-eval-job @ ed-eval-job-length @ s" : change" et-contains 0= et-ok ea-finish
    ea-multiline 45 0 ed-unit-end 32 = et-ok
    s" " ed-text ed-buffer 300 65 fill 10 ed-buffer 300 + c! 301 ed-length !
    ed-baseline ed-release 301 allocate throw ed-baseline !
    ed-buffer ed-baseline @ 301 move 301 ed-baseline-length !
    1 ed-system-buffer ! ed-mark-live
    ed-checkpoint ed-length @ ed-cursor ! s" : short-word 1 ;" ed-insert ea-switch
    ed-evaluating @ et-ok
    ed-eval-job @ ed-eval-job-length @ s" : short-word 1 ;" et-contains et-ok ea-finish
    ed-eval-discard s" " ed-text 0 ed-focus ! 0 ed-mode ! ;

\ Repeat the previous slash search on empty Enter, including wrapping and no prior pattern.
: en-repeat-search ( -- )
    s" one two one" ed-text
    3 ed-prompt s" one" ed-line swap move 3 ed-line-length ! ed-submit
    ed-cursor @ 8 = et-ok ed-search ed-counted s" one" compare 0= et-ok
    3 ed-prompt ed-submit ed-cursor @ 0= et-ok
    ed-search ed-counted s" one" compare 0= et-ok
    ed-mode @ 0= et-ok ed-focus @ 0= et-ok ed-line-length @ 0= et-ok
    3 ed-prompt ed-submit ed-cursor @ 8 = et-ok
    110 ed-normal-key ed-cursor @ 0= et-ok
    3 ed-prompt s" two" ed-line swap move 3 ed-line-length ! ed-submit
    ed-cursor @ 4 = et-ok ed-search ed-counted s" two" compare 0= et-ok
    3 ed-prompt ed-submit ed-cursor @ 4 = et-ok
    0 ed-search c! 3 ed-prompt ed-submit ed-cursor @ 4 = et-ok
    ed-search c@ 0= et-ok ed-mode @ 0= et-ok ed-focus @ 0= et-ok ;

\ Run the editor model without a display or GPU.
et-model et-more et-display en-navigation ea-model en-repeat-search

\ Exercise actual immediate REPL words with the editor routing enabled.
1 ed-opened ! ['] ed-output to cli-writer

locate ed-goto-line

0 ed-opened ! 0 to cli-writer ed-buffer ed-cursor @ + 14 s" : ed-goto-line" compare 0= et-ok

1 ed-opened ! ['] ed-output to cli-writer

where ed-goto-line

0 ed-opened ! 0 to cli-writer ed-reference-valid? et-ok ed-reference-count @ 2 > et-ok

where-next

ed-reference-index @ 1 = et-ok

where-prev

ed-reference-index @ 0= et-ok

1 goto-line

ed-cursor @ 0= et-ok

et-number @ . s" editor regressions passed" type cr bye

