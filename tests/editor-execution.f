\ Count the stopped-view assertions independently of existing model checks.
variable es-checks

\ Fail with a numbered assertion while retaining ordinary terminal diagnostics.
: es-ok ( flag -- )
    1 es-checks +! 0= if 0 to cli-writer s" execution view regression " type es-checks @ . cr 1 sys_exit, then ;

\ Count real calls after continuing the stopped program.
variable es-counter

\ Preserve the first call's source offset across stepping and repeated calls.
variable es-first-source

\ Preserve document identity while testing dirty source handling.
variable es-document

\ Preserve a decoded second-call instruction address.
variable es-second-pc

\ Callee used to check stepping into another native definition.
: es-leaf
    1 es-counter +! ;

\ Retain the actual compiled callee before later source shadows its name.
s" es-leaf" dev-find constant es-original-leaf

\ Repeat a call, with source spellings in strings, comments, and parsed operands.
: es-root
    es-leaf
    \ es-leaf is documentation rather than a compiled call.
    s" es-leaf" 2drop ['] es-leaf drop
    1 drop 2 drop 3 drop 4 drop 5 drop 6 drop 7 drop 8 drop 9 drop
    es-leaf ;

\ Shadow the callee with the same header while the existing caller retains its old code.
: es-leaf
    99 es-counter ! ;

\ Decode the second real call independently, allowing its tail-call encoding.
: es-second-break ( -- )
    {: | pc finish count target :}
    s" es-root" dev-find @ >code to pc pc ed-visible-end to finish
    es-original-leaf @ >code to target 0 to count
    begin pc finish < while
        pc dis.cursor ! finish dis.limit ! 0 dis.image ! dis.decode
        dis.form @ operand.target = if
            dis.opcode @ $e8 = dis.opcode @ $e9 = or dis.immediate @ target = and if
                count 1+ to count count 2 = if dis.start @ es-second-pc ! then
            then
        then dis.cursor @ to pc
    repeat count 2 = es-ok es-second-pc @ break-at ;

\ Keep see formatting inside the cache rather than writing it to the transcript.
: es-update ( -- )
    {: | writer :} cli-writer to writer
    ['] ed-output to cli-writer ed-execution-update writer to cli-writer ;

\ Require both execution subpanes to remain inside their shared workspace/footer.
: es-layout ( width height -- )
    ed-layout ed-instruction-box 16 + @ 0> es-ok ed-instruction-box 24 + @ 0> es-ok
    ed-instruction-box @ ed-source-box @ >= es-ok
    ed-instruction-box @ ed-instruction-box 16 + @ + ed-source-box @ ed-source-box 16 + @ + <= es-ok
    ed-instruction-box 8 + @ ed-instruction-box 24 + @ + ed-mode-box 8 + @ <= es-ok
    ed-source-text-box 8 + @ ed-source-text-box 24 + @ + ed-mode-box 8 + @ <= es-ok ;

\ Check the exact next call token, the complete instruction cache, and dirty revisions.
: es-root-check ( -- )
    es-update ed-execution-active? es-ok
    ed-execution-entry @ s" es-root" dev-find = es-ok
    ed-instruction-count @ 16 > es-ok ed-instruction-current @ 0= es-ok
    ed-instructions @ @ trap-registers 128 + @ = es-ok
ed-instructions @ 24 + 2 s" 0x" compare 0= es-ok
    ed-instructions @ -1 ed-instruction-text ed-instructions @ 16 + @ < es-ok
    20 ed-instructions @ 24 + 20 compare 0= es-ok
    ed-execution-source-valid? es-ok ed-execution-ordinal @ 1 = es-ok ed-execution-calls @ 2 = es-ok
    ed-buffer ed-execution-source @ + ed-execution-length @ s" es-leaf" compare 0= es-ok
    ed-execution-source @ es-first-source ! ed-document-id @ es-document !
    5120 1440 es-layout
    ed-source-text-box @ ed-instruction-box @ < es-ok
    ed-source-text-box 8 + @ ed-instruction-box 8 + @ = es-ok
    ed-mode-box 8 + @ ed-repl-box 8 + @ = es-ok
    1600 1100 es-layout
    ed-source-text-box 8 + @ ed-source-text-box 24 + @ + ed-instruction-box 8 + @ < es-ok
    1400 1000 es-layout
    ed-checkpoint 0 ed-cursor ! s"  " ed-insert ed-execution-source-valid? 0= es-ok
    es-update ed-dirty? es-ok ed-document-id @ es-document @ = es-ok
    ed-execution-source @ es-first-source @ 1+ = es-ok
    ed-undo-edit es-update ed-dirty? 0= es-ok ed-execution-source @ es-first-source @ = es-ok ;

\ Stepping a call follows the callee and falls back to its definition for inline instructions.
: es-leaf-check ( -- )
    es-update ed-execution-entry @ es-original-leaf = es-ok
    ed-execution-source-valid? es-ok
    ed-buffer ed-execution-source @ + ed-execution-length @ s" es-leaf" compare 0= es-ok
    ed-execution-source @ es-original-leaf 16 + @ = es-ok
    ed-instruction-current @ 0= es-ok ed-execution-ordinal @ 0= es-ok ;

\ Distinguish a later identical source word from comments, literals, and its first call.
: es-second-check ( -- )
    es-update ed-execution-entry @ s" es-root" dev-find = es-ok
    ed-execution-pc @ es-second-pc @ = es-ok ed-instruction-current @ 0> es-ok
    ed-execution-source-valid? es-ok ed-execution-ordinal @ 2 = es-ok
    ed-execution-source @ es-first-source @ > es-ok
    ed-buffer ed-execution-source @ + ed-execution-length @ s" es-leaf" compare 0= es-ok ;

\ Continuing restores the full editor viewport and preserves integer/floating stacks.
: es-complete ( -- )
    777 = es-ok fdepth 8 = es-ok es-counter @ 2 = es-ok
    ed-execution-active? 0= es-ok es-update ed-instruction-count @ 0= es-ok
    ed-execution-source-valid? 0= es-ok
    5120 1440 ed-layout ed-instruction-box 16 + @ 0= es-ok
    ed-source-text-box 16 + @ ed-source-box 16 + @ = es-ok
    s" execution view passed" type cr ;

es-second-break s" es-root" dev-find ed-break-set 777 1e 2e 3e 4e 5e 6e 7e 8e es-root es-complete bye

