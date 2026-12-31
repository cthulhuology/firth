\ Stopped execution: native instruction rows and validated source-word highlights.

\ Current interrupted instruction address; zero while the execution view is hidden.
variable ed-execution-pc

\ Visible dictionary definition containing the stopped instruction.
variable ed-execution-entry

\ Heap instruction rows: address, length, formatted length, then up to 520 text bytes.
variable ed-instructions

\ Number of populated instruction rows.
variable ed-instruction-count

\ Allocated instruction row capacity.
variable ed-instruction-capacity

\ Row containing the interrupted instruction, or minus one when it cannot be decoded.
variable ed-instruction-current

\ First visible instruction row; mouse scrolling does not modify the saved PC.
variable ed-instruction-top

\ Horizontal text scroll for long see output.
variable ed-instruction-left

\ Source token byte position in the editable document, or minus one if unavailable.
variable ed-execution-source

\ Byte length of the highlighted source word.
variable ed-execution-length

\ Document identity owning the execution highlight.
variable ed-execution-document

\ Document revision owning the execution highlight.
variable ed-execution-revision

\ One-based same-target call ordinal at the current native instruction.
variable ed-execution-ordinal

\ Total same-target direct calls in the current native definition.
variable ed-execution-calls

\ Show execution only for a visible debugger stop, excluding quiet service ticks.
: ed-execution-active? ( -- flag ) trapped? ed-yield-pending @ 0= and ;

\ Grow the instruction cache without truncating large definitions.
: ed-instruction-reserve ( -- )
    {: | capacity fresh :}
    ed-instruction-count @ ed-instruction-capacity @ < if exit then
    ed-instruction-capacity @ 2* 128 max to capacity capacity 544 * allocate throw to fresh
    ed-instructions @ if
        ed-instructions @ fresh ed-instruction-count @ 544 * move ed-instructions @ free throw
    then fresh ed-instructions ! capacity ed-instruction-capacity ! ;

\ Collapse only the fixed byte-column padding when a narrow SEE pane needs operand space.
: ed-instruction-text ( row compact -- address length )
    {: row compact | prefix suffix :}
    compact 0= if row 24 + row 16 + @ exit then
    20 row 8 + @ 3 * + to prefix
    row 16 + @ 65 - 0 max to suffix
    row 24 + ed-panel prefix move
    row 24 + 65 + ed-panel prefix + suffix move
    ed-panel prefix suffix + ;

\ Verify a visible dictionary name before consulting its retained source.
: ed-execution-retained? ( entry -- flag )
    {: entry | offset length :} entry 16 + @ to offset entry 8 + @ to length
    offset 0< 0= length 0> and offset >SOURCE @d < and
    length >SOURCE @d offset - <= and ;

\ Bound a definition's retained tokens by the next named source entry.
: ed-execution-source-end ( entry -- end )
    {: entry | node offset finish :} >SOURCE @d to finish >LAST @d to node
    begin node @ while node 8 + @ 0> if node 16 + @ to offset
        offset entry 16 + @ > offset finish < and if offset to finish then
    then node 24 - to node repeat source-origin finish + ;

\ Skip a bounded source string or comment without altering the compiler parser.
: ed-execution-skip ( position finish delimiter -- next )
    {: position finish delimiter :}
    begin position finish < while
        position c@ delimiter = if position 1+ exit then position 1+ to position
    repeat position ;

\ Find the selected target's source token, ignoring comments, strings, and parsed operands.
: ed-execution-call-token ( entry target -- token|0 )
    {: entry target | p finish start length count found skip locals :}
    entry 16 + @ source-origin + entry 8 + @ + to p entry ed-execution-source-end to finish
    0 to count 0 to found 0 to skip 0 to locals
    begin p finish < while
        p c@ 32 <= if p 1+ to p else
            p to start begin p finish < if p c@ 32 > else 0 then while p 1+ to p repeat
            p start - to length
            start length s" \" compare 0= if p finish 10 ed-execution-skip to p else
            start length s" (" compare 0= if p finish 41 ed-execution-skip to p else
            length 2 = if start 1+ c@ 34 = else 0 then if
                start c@ dup 115 = over 122 = or over 99 = or swap 46 = or if
                    p finish 34 ed-execution-skip to p
                then
            else
                start length s" {:" compare 0= if 1 to locals else
                start length s" :}" compare 0= if 0 to locals else
                locals 0= if
                    skip if 0 to skip else
                        start length s" [']" compare 0=
                        start length s" [char]" compare 0= or
                        start length s" to" compare 0= or
                        start length s" offset" compare 0= or
                        start length s" offset6" compare 0= or
                        start length s" offset7" compare 0= or if 1 to skip else
                            start length target 16 + @ source-origin + target 8 + @ compare 0= if
                                count 1+ to count count ed-execution-ordinal @ = if start to found then
                            then
                        then
                    then
                then then then
            then then then
        then
    repeat count ed-execution-calls @ = if found else 0 then ;

\ Resolve an exact direct-call source token only when token and instruction counts agree.
: ed-execution-call-source ( entry pc -- source|0 )
    {: entry pc | finish address target next :}
    pc dis.cursor ! pc 15 + code-limit min dis.limit ! 0 dis.image ! dis.decode
    dis.form @ operand.target <> if 0 exit then
    dis.opcode @ $e8 <> dis.opcode @ $e9 <> and if 0 exit then
    dis.immediate @ to address address ed-label to target
    target 0= if 0 exit then target ed-execution-retained? 0= if 0 exit then
    0 ed-execution-ordinal ! 0 ed-execution-calls !
    entry @ >code to next next ed-visible-end to finish
    begin next finish < while
        next dis.cursor ! finish dis.limit ! 0 dis.image ! dis.decode
        dis.form @ operand.target = if
            dis.opcode @ $e8 = dis.opcode @ $e9 = or dis.immediate @ address = and if
                1 ed-execution-calls +!
                dis.start @ pc = if ed-execution-calls @ ed-execution-ordinal ! then
            then
        then dis.cursor @ to next
    repeat
    entry target ed-execution-call-token dup if target 8 + @ ed-execution-length ! then ;

\ Prefer the retained location of the actual code version over a newer same-name definition.
: ed-execution-definition ( entry -- position|-1 )
    {: entry | position length newest :}
    entry ed-entry-source dev-line-start source-origin - to position
    entry 16 + @ entry 8 + @ + to length
    ed-system-buffer @ length ed-length @ <= and if
        ed-buffer length source-origin length compare 0= if position exit then
    then
    entry 16 + @ source-origin + entry 8 + @ dev-find to newest
    newest entry <> if -1 exit then entry ed-current-definition ;

\ Select a trustworthy current-document token without replacing unsaved source.
: ed-execution-source-select ( -- )
    {: | entry position original token delta length :}
    -1 ed-execution-source ! 0 ed-execution-length ! ed-execution-entry @ to entry
    entry 0= if exit then entry ed-execution-retained? 0= if exit then
    entry ed-execution-definition to position
    position 0< ed-dirty? 0= and if
        entry ed-browse entry ed-execution-definition to position
    then position 0< if exit then
    entry ed-entry-source dev-line-start to original
    entry ed-execution-pc @ ed-execution-call-source to token
    token 0= if entry 16 + @ source-origin + to token entry 8 + @ ed-execution-length ! then
    token original - to delta ed-execution-length @ to length
    position delta + length + ed-length @ <= if
        ed-buffer position + delta length + original delta length + compare 0= if
            position delta + ed-execution-source !
        then
    then
    ed-execution-source @ 0< if
        entry 16 + @ source-origin + original - to delta entry 8 + @ to length
        position delta + length + ed-length @ <= if
            ed-buffer position delta + + length entry 16 + @ source-origin + length compare 0= if
                position delta + ed-execution-source ! length ed-execution-length !
            then
        then
    then
    ed-execution-source @ 0< 0= if
        ed-execution-source @ ed-cursor !
        ed-cursor @ ed-top @ < if ed-cursor @ ed-bol ed-top ! then
    then
    ed-document-id @ ed-execution-document ! ed-revision @ ed-execution-revision ! ;

\ Test the highlight independently of editable cursor/search state.
: ed-execution-source-valid? ( -- flag )
    ed-execution-active? ed-execution-source @ 0< 0= and ed-execution-length @ 0> and
    ed-execution-document @ ed-document-id @ = and ed-execution-revision @ ed-revision @ = and ;

\ Cache the complete native definition with the same bounded decoder and text as see.
: ed-execution-update ( -- )
    {: | pc entry address finish row :}
    0 ed-instruction-count ! -1 ed-instruction-current ! -1 ed-execution-source !
    0 ed-execution-ordinal ! 0 ed-execution-calls !
    0 ed-execution-entry ! 0 ed-execution-pc !
    ed-execution-active? 0= if exit then
    trap-registers 128 + @ to pc pc ed-execution-pc !
    pc code-origin >= pc code-limit < and if
        pc ed-nearest to entry entry ed-execution-entry !
        entry if entry @ >code else pc then to address address ed-visible-end to finish
    else
        pc 'SCRATCH @d >= pc 'SCRATCH @d 4096 + < and if
            pc to address 'SCRATCH @d 4096 + pc 256 + min to finish
        else exit then
    then
    address dis.cursor ! finish dis.limit ! 0 dis.image !
    begin dis.cursor @ finish < while
        dis.decode ed-instruction-reserve
        ed-instructions @ ed-instruction-count @ 544 * + to row
        dis.start @ row ! dis.cursor @ dis.start @ - row 8 + !
        pc dis.start @ >= pc dis.cursor @ < and if ed-instruction-count @ ed-instruction-current ! then
        ed-panel ed-format dis.print ed-formatted 520 min dup row 16 + ! row 24 + swap move
        1 ed-instruction-count +!
    repeat
    ed-instruction-current @ 3 - 0 max ed-instruction-top ! 0 ed-instruction-left !
    ed-execution-source-select ;

