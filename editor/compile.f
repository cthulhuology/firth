\ Snapshot compilation and automatic evaluation when entering the REPL.

\ Immutable full document captured for the current compilation.
variable ed-eval-source

\ Captured full document length.
variable ed-eval-source-length

\ Identity of the document being compiled.
variable ed-eval-document-id

\ Revision captured before compilation starts.
variable ed-eval-revision

\ Debugger context in which the queued compilation began.
variable ed-eval-trapped

\ Immutable text actually fed to the native reader.
variable ed-eval-job

\ Bytes in the queued source job.
variable ed-eval-job-length

\ Hash table of unchanged baseline source units, storing offset and length.
variable ed-unit-table

\ Power-of-two number of source-unit table slots.
variable ed-unit-capacity

\ Final nonempty baseline unit, allowing new text appended without a blank separator.
variable ed-unit-tail

\ Full bytes in the final nonempty baseline unit.
variable ed-unit-tail-length

\ Ignore trailing source whitespace when matching already compiled units.
: ed-unit-key-length ( a n -- n' )
    {: a n :} begin n 0> if a n + 1- c@ 32 <= else 0 then while n 1- to n repeat n ;

\ Release one optional heap buffer and clear its owner.
: ed-release ( variable -- ) dup @ ?dup if free throw then 0 swap ! ;

\ Discard a finished, failed, or superseded job without changing the live baseline.
: ed-eval-discard ( -- )
    ed-eval-source ed-release ed-eval-job ed-release ed-unit-table ed-release
    0 ed-evaluating ! 0 ed-eval-finishing ! 0 ed-eval-job-length ! 0 ed-eval-focus ! ;

\ Find a physical line boundary in an arbitrary immutable source snapshot.
: ed-source-eol ( a n p -- end )
    {: a n p :} begin p n < while a p + c@ 10 = if p exit then p 1+ to p repeat p ;

\ Recognize quoted source tokens without treating their contents as code.
: ed-source-string? ( a n -- flag )
    {: a n | c :} n 2 <> if 0 exit then a 1+ c@ 34 <> if 0 exit then
    a c@ to c c 115 = c 122 = or c 46 = or c 99 = or ;

\ Bound a scratch-separated source unit, preserving blank lines inside literals/comments.
: ed-unit-end ( a n start -- finish )
    {: a n start | p finish mode token length blank :}
    start to p 0 to mode
    begin p n < while
        a n p ed-source-eol to finish -1 to blank
        finish p ?do a i + c@ 32 > if 0 to blank then loop
        blank mode 0= and if finish 1+ n min exit then
        begin p finish < while
            mode if
                a p + c@ mode 1 = if 34 else 41 then = if 0 to mode then p 1+ to p
            else a p + c@ 32 <= if p 1+ to p else
                p to token
                begin p finish < if a p + c@ 32 > else 0 then while p 1+ to p repeat
                p token - to length
                a token + length s" \" compare 0= if finish to p else
                    a token + length s" (" compare 0= if 2 to mode else
                        a token + length ed-source-string? if 1 to mode then
                    then
                then
            then then
        repeat finish 1+ n min to p
    repeat n ;

\ Hash a bounded source unit; every candidate is also compared byte for byte.
: ed-unit-hash ( a n -- hash )
    {: a n | hash :} 5381 to hash n 0 ?do hash 33 * a i + c@ xor to hash loop hash ;

\ Locate the first empty or byte-identical baseline table slot.
: ed-unit-slot ( a n -- slot found )
    {: a n | slot offset :}
    a n ed-unit-key-length to n n 0= if 0 -1 exit then
    a n ed-unit-hash ed-unit-capacity @ 1- and to offset
    begin
        ed-unit-table @ offset 16 * + to slot
        slot 8 + @ 0= if slot 0 exit then
        slot 8 + @ n = if
            ed-baseline @ slot @ + n a n compare 0= if slot -1 exit then
        then offset 1+ ed-unit-capacity @ 1- and to offset
    again ;

\ Index complete baseline units once before selecting changed system source.
: ed-unit-index ( -- )
    {: | p finish units capacity slot :}
    0 to p 0 to units
    begin p ed-baseline-length @ < while
        ed-baseline @ ed-baseline-length @ p ed-unit-end to p units 1+ to units
    repeat
    128 to capacity begin capacity units 2* < while capacity 2* to capacity repeat
    capacity ed-unit-capacity ! capacity 16 * allocate throw dup ed-unit-table ! capacity 16 * erase
    0 ed-unit-tail ! 0 ed-unit-tail-length !
    0 to p begin p ed-baseline-length @ < while
        ed-baseline @ ed-baseline-length @ p ed-unit-end to finish
        ed-baseline @ p + finish p - ed-unit-key-length if
            p ed-unit-tail ! finish p - ed-unit-tail-length !
        then
        ed-baseline @ p + finish p - ed-unit-slot if drop else
            to slot p slot ! ed-baseline @ p + finish p - ed-unit-key-length slot 8 + !
        then finish to p
    repeat ;

\ Append one physical newline to a bounded compilation job.
: ed-job-newline ( -- )
    10 ed-eval-job @ ed-eval-job-length @ + c! 1 ed-eval-job-length +! ;

\ Keep exactly the necessary scratch boundary when joining changed source units.
: ed-job-separate ( -- )
    ed-eval-job-length @ if
        ed-eval-job @ ed-eval-job-length @ + 1- c@ 10 <>
    else -1 then if ed-job-newline then
    ed-eval-job-length @ 2 < if ed-job-newline else
        ed-eval-job @ ed-eval-job-length @ + 2 - c@ 10 <> if ed-job-newline then
    then ;

\ Copy changed system units, excluding unchanged source and embedded startup effects.
: ed-eval-changes ( -- )
    {: | p finish length :}
    ed-unit-index 0 to p
    begin p ed-eval-source-length @ < while
        ed-eval-source @ ed-eval-source-length @ p ed-unit-end to finish
        finish p - to length
        ed-unit-tail-length @ dup 0> swap length < and if
            ed-eval-source @ p + ed-unit-tail-length @
            ed-baseline @ ed-unit-tail @ + ed-unit-tail-length @ compare 0= if
                p ed-unit-tail-length @ + to p finish p - to length
            then
        then
        ed-eval-source @ p + length ed-unit-slot nip 0= if
            ed-eval-source @ p + ed-eval-job @ ed-eval-job-length @ + length move
            length ed-eval-job-length +!
            ed-job-separate
        then finish to p
    repeat ed-unit-table ed-release ;

\ Validate every queued line before running any of the snapshot.
: ed-eval-validate ( -- )
    {: | p finish :} 0 to p
    begin p ed-eval-job-length @ < while
        ed-eval-job @ ed-eval-job-length @ p ed-source-eol to finish
        finish p - 256 > s" a document line exceeds the REPL's 256-byte limit" ?err
        finish 1+ to p
    repeat ;

\ Prepare an immutable job, using changed system units only for automatic switches.
: ed-eval-prepare ( changes-only -- )
    {: changes-only :}
    ed-eval-discard 0 ed-eval-failed !
    ed-document-id @ ed-eval-document-id ! ed-revision @ ed-eval-revision !
    trapped? 0<> ed-eval-trapped ! ed-length @ ed-eval-source-length !
    ed-length @ 1 max allocate throw ed-eval-source !
    ed-buffer ed-eval-source @ ed-length @ move
    ed-length @ 3 * 4 + allocate throw ed-eval-job ! 0 ed-eval-job-length !
    changes-only ed-system-buffer @ and if ed-eval-changes else
        ed-eval-source @ ed-eval-job @ ed-length @ move ed-length @ ed-eval-job-length !
    then ed-eval-validate 0 ed-eval ! 1 ed-evaluating ! ;

\ Clean up preparation failures before reporting the original compiler diagnostic.
: ed-eval-start ( changes-only -- )
    ['] ed-eval-prepare catch dup if >r drop ed-eval-discard r> throw then drop ;

\ Compile the entire current document explicitly through the ordinary native reader.
: ed-eval-document ( -- ) 0 ed-eval-start ;

\ Commit only after the final blank line has executed without a diagnostic.
: ed-eval-complete ( -- )
    {: | focus :}
    ed-eval-finishing @ 0= if exit then
    trapped? 0<> ed-eval-trapped @ <> ed-yield-pending @ or if exit then
    ed-eval-focus @ to focus 0 ed-eval-finishing !
    ed-document-id @ ed-eval-document-id @ <> if
        ed-eval-discard s" Source changed during compilation; switch to REPL to compile it." ed-message exit
    then
    ed-eval-document-id @ ed-compiled-document ! ed-eval-revision @ ed-compiled-revision !
    ed-eval-trapped @ ed-compiled-trap !
    ed-eval-trapped @ 0= if
        ed-baseline ed-release ed-eval-source @ ed-baseline ! 0 ed-eval-source !
        ed-eval-source-length @ ed-baseline-length !
    then
    ed-eval-discard focus if 1 ed-focus ! 0 ed-mode ! then
    s" Source compiled." ed-message ;

\ Enter the REPL only after compiling source not already represented by the runtime.
: ed-focus-repl ( -- )
    ed-focus @ ed-mode @ 2 < and if exit then
    ed-evaluating @ ed-eval-finishing @ or if exit then
    ed-compiled-trap @ trapped? 0= and if 0 ed-compiled-document ! then
    ed-compiled-document @ ed-document-id @ = ed-compiled-revision @ ed-revision @ = and if
        1 ed-focus ! 0 ed-mode ! exit
    then
    1 ed-eval-start 1 ed-eval-focus ! 0 ed-focus ! 0 ed-mode !
    ed-eval-job-length @ 0= if
        0 ed-evaluating ! 1 ed-eval-finishing ! ed-eval-complete
    else s" Compiling source before entering REPL..." ed-message then ;

\ Supply immutable queued lines followed by the native blank-line scratch boundary.
: ed-eval-next ( -- )
    {: | start finish :}
    ed-eval @ ed-eval-job-length @ >= if
        0 ed-evaluating ! 1 ed-eval-finishing ! s" " ed-queue exit
    then ed-eval @ to start
    ed-eval-job @ ed-eval-job-length @ start ed-source-eol to finish
    ed-eval-job @ start + finish start - ed-queue finish 1+ ed-eval ! ;

