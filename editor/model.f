\ Native editor document, undo journal, transcript, and command history.

\ Mark all session storage as process-local.
here 'DATA @d - constant editor-data-start

\ Editable UTF-8 byte buffer; vi motions operate on bytes.
create ed-buffer 4194304 allot

\ Number of document bytes.
variable ed-length

\ Insertion point in the document.
variable ed-cursor

\ Monotonic document identity, distinct from undoable revisions.
variable ed-document-id

\ First visible document byte.
variable ed-top

\ Zero for normal, one for insert, two for command, three for search.
variable ed-mode

\ Current document revision.
variable ed-revision

\ Revision last written to disk.
variable ed-saved

\ Monotonically increasing document revision.
variable ed-serial

\ Head of the undo snapshot journal.
variable ed-undo

\ Head of the redo snapshot journal.
variable ed-redo

\ Counted document filename.
create ed-path 257 allot

\ Linewise vi clipboard.
create ed-yank 4194304 allot

\ Byte count in the vi clipboard.
variable ed-yanked

\ Counted source search pattern.
create ed-search 257 allot

\ Pending normal-mode operator.
variable ed-prefix

\ Pending vi repeat count.
variable ed-count

\ Counted status message.
create ed-status 257 allot

\ Editable always-present REPL or command line.
create ed-line 257 allot

\ Bytes in the command line.
variable ed-line-length

\ Insertion point in the command line.
variable ed-line-cursor

\ Zero for source, one for the persistent REPL.
variable ed-focus

\ Next document byte queued for evaluation.
variable ed-eval

\ True while feeding document lines to the native compiler.
variable ed-evaluating

\ Heap snapshot of source last known to match the live runtime.
variable ed-baseline

\ Bytes in the live-source snapshot.
variable ed-baseline-length

\ Document identity last compiled successfully.
variable ed-compiled-document

\ Revision last compiled successfully.
variable ed-compiled-revision

\ True when the last compilation belongs only to a stopped debugger context.
variable ed-compiled-trap

\ True until the terminating blank line returns successfully.
variable ed-eval-finishing

\ True when a queued compilation failed or was cancelled.
variable ed-eval-failed

\ Request REPL focus only after automatic compilation succeeds.
variable ed-eval-focus

\ Allocated complete transcript.
variable ed-log

\ Bytes retained in the complete transcript.
variable ed-log-length

\ Allocated transcript capacity.
variable ed-log-capacity

\ Transcript scrollback in wrapped display rows.
variable ed-log-scroll

\ First retained transcript byte shown after clearing the display.
variable ed-log-start

\ True when the document contains the navigable retained system source.
variable ed-system-buffer

\ First command history record.
variable ed-history

\ Last command history record.
variable ed-history-last

\ Monotonically increasing history identifier.
variable ed-history-count

\ History record selected for REPL recall.
variable ed-history-recall

\ Next command record queued for replay.
variable ed-replay

\ Last original history record in the replay range.
variable ed-replay-last

\ Bytes queued for the native REPL.
variable ed-ready

\ Next source line queued for the compiler.
create ed-pending 257 allot

\ Decode an editor counted string without RDNA's global count name.
: ed-counted ( a -- a+1 n ) dup 1+ swap c@ ;

\ Keep the destination path distinct from the CLI's shared path scratch.
create ed-file-name 257 allot

\ Reserve an exclusive sibling name while replacing a saved document.
create ed-save-name 280 allot

\ Retain file metadata while preserving existing access permissions.
create ed-file-stat 144 allot


\ Store a bounded counted message.
: ed-message ( a n -- ) 255 min dup ed-status c! ed-status 1+ swap move ;

\ Record a source buffer already represented by the live runtime.
: ed-mark-live ( -- )
    ed-document-id @ ed-compiled-document ! ed-revision @ ed-compiled-revision !
    trapped? 0<> ed-compiled-trap ! ;

\ Cancel queued compilation on a native diagnostic without losing editor text.
: ed-compile-failed ( -- )
    ed-evaluating @ ed-eval-finishing @ or if
        1 ed-eval-failed ! 0 ed-evaluating ! 0 ed-eval-finishing !
        ed-eval-focus @ if 0 ed-focus ! 0 ed-mode ! then 0 ed-eval-focus !
        s" Compilation failed; fix the source and switch to REPL to retry." ed-message
    then ;

\ Return whether the document differs from its last saved revision.
: ed-dirty? ( -- flag ) ed-revision @ ed-saved @ <> ;

\ Release a complete linked snapshot journal.
: ed-free-journal ( node -- )
    begin dup while dup @ swap free throw repeat drop ;

\ Snapshot the current document onto a journal; failed allocation changes nothing.
: ed-snapshot ( journal -- )
    {: | journal node :}
    to journal
    ed-length @ 40 + allocate throw to node
    journal @ node ! ed-length @ node 8 + ! ed-cursor @ node 16 + !
    ed-revision @ node 24 + ! ed-top @ node 32 + !
    ed-buffer node 40 + ed-length @ move node journal ! ;

\ Start one undo group and discard the abandoned redo branch.
: ed-checkpoint ( -- )
    ed-undo ed-snapshot ed-redo @ ed-free-journal 0 ed-redo ! ;

\ Restore one journal entry while retaining the present document on the other.
: ed-restore ( source-journal destination -- )
    {: source-journal destination | node :}
    source-journal @ dup 0= if drop s" journal is empty" ed-message exit then to node
    destination ed-snapshot node @ source-journal ! node 8 + @ ed-length !
    node 16 + @ ed-cursor ! node 24 + @ ed-revision ! node 32 + @ ed-top !
    node 40 + ed-buffer ed-length @ move node free throw ;

\ Undo the last insert session or normal-mode edit.
: ed-undo-edit ( -- ) ed-undo ed-redo ed-restore ;

\ Reapply the last undone edit.
: ed-redo-edit ( -- ) ed-redo ed-undo ed-restore ;

\ Assign a fresh revision after changing document bytes.
: ed-changed ( -- ) 1 ed-serial +! ed-serial @ ed-revision ! ;

\ Reset navigation and journals after successfully replacing a document.
: ed-reset-document ( -- )
    ed-undo @ ed-free-journal ed-redo @ ed-free-journal
    1 ed-document-id +! 0 ed-compiled-document !
    0 ed-undo ! 0 ed-redo ! 0 ed-cursor ! 0 ed-top ! 0 ed-system-buffer !
    0 ed-mode ! 0 ed-prefix ! 0 ed-count ! 0 ed-revision ! 0 ed-saved ! ;

\ Replace the document with counted text, preserving byte contents exactly.
: ed-text ( a n -- )
    {: a n | fresh :}
    n 4194304 > s" document exceeds 4 MiB" ?err n 1 max allocate throw to fresh
    a fresh n move a ed-buffer n move n ed-length ! ed-reset-document 0 ed-path c!
    ed-baseline @ if ed-baseline @ free throw then
    fresh ed-baseline ! n ed-baseline-length ! ;

\ Insert bytes at the cursor with overlap-safe movement.
: ed-insert ( a n -- )
    {: | a n p :}
    to n to a
    ed-length @ n + 4194304 > s" document exceeds 4 MiB" ?err
    ed-length @ to p
    begin p ed-cursor @ > while p 1- to p ed-buffer p + c@ ed-buffer p n + + c! repeat
    a ed-buffer ed-cursor @ + n move n ed-length +! n ed-cursor +! ed-changed ;

\ Remove exactly a bounded range and leave the cursor at its beginning.
: ed-delete ( start n -- )
    {: | start n :}
    to n to start
    start 0 max ed-length @ min to start n 0 max ed-length @ start - min to n
    ed-buffer start n + + ed-buffer start + ed-length @ start n + - move
    n negate ed-length +! start ed-cursor ! ed-changed ;

\ Find the first byte of the cursor's physical line.
: ed-bol ( p -- p' )
    begin dup 0> while dup 1- ed-buffer + c@ 10 = if exit then 1- repeat ;

\ Find the newline or buffer end after a byte position.
: ed-eol ( p -- p' )
    begin dup ed-length @ < while dup ed-buffer + c@ 10 = if exit then 1+ repeat ;

\ Move vertically while keeping the current column where possible.
: ed-up ( -- )
    {: | p start prev :}
    ed-cursor @ dup ed-bol dup 0= if 2drop exit then
    to start to p start 1- ed-bol to prev
    prev p start - + start 1- min ed-cursor ! ;

\ Move down one physical line with a bounded column.
: ed-down ( -- )
    ed-cursor @ dup ed-bol - ed-cursor @ ed-eol dup ed-length @ >= if 2drop exit then
    1+ dup ed-eol >r + r> min ed-cursor ! ;

\ Move to the beginning of the next whitespace-separated word.
: ed-word-next ( -- )
    begin ed-cursor @ ed-length @ < if ed-buffer ed-cursor @ + c@ 32 > else 0 then while 1 ed-cursor +! repeat
    begin ed-cursor @ ed-length @ < if ed-buffer ed-cursor @ + c@ 32 <= else 0 then while 1 ed-cursor +! repeat ;

\ Move to the beginning of the preceding whitespace-separated word.
: ed-word-prev ( -- )
    begin ed-cursor @ 0> if ed-buffer ed-cursor @ + 1- c@ 32 <= else 0 then while -1 ed-cursor +! repeat
    begin ed-cursor @ 0> if ed-buffer ed-cursor @ + 1- c@ 32 > else 0 then while -1 ed-cursor +! repeat ;

\ Search forward or backward with wraparound, without reading past the document.
: ed-find ( direction -- found )
    {: | direction p steps n :}
    to direction
    ed-search c@ to n n 0= if 0 exit then ed-cursor @ to p
    ed-length @ 1+ to steps
    begin steps while
        p direction + ed-length @ 1+ + ed-length @ 1+ mod to p
        p n + ed-length @ <= if
            ed-buffer p + n ed-search 1+ n compare 0= if p ed-cursor ! -1 exit then
        then steps 1- to steps
    repeat s" pattern not found" ed-message 0 ;

\ Open a file without losing the current buffer or leaking a failed read descriptor.
: ed-open ( a n -- )
    {: a n | fd bytes temp got ior :}
    n 255 > s" path exceeds 255 bytes" ?err
    a n r/o open-file to ior to fd
    ior s" cannot open file" ?err
    fd file-size to ior drop to bytes
    ior if fd close-file drop s" cannot measure file" errmsg! -2 throw then
    bytes 4194304 > if fd close-file drop s" document exceeds 4 MiB" errmsg! -2 throw then
    bytes 1 max allocate to ior to temp
    ior if fd close-file drop s" cannot allocate document" errmsg! -2 throw then
    temp bytes fd read-file to ior to got fd close-file ior or to ior
    ior got bytes <> or if temp free drop s" cannot read complete document" errmsg! -2 throw then
    temp bytes ed-text temp free throw n ed-path c! a ed-path 1+ n move
    s" file opened" ed-message ;

\ Save through an exclusive sibling, preserving permissions and dirty state on failure.
: ed-write ( -- )
    {: | fd ior mode n :}
    ed-path c@ 0= s" use :w filename to name the buffer" ?err
    ed-path ed-counted ed-file-name zplace
    ed-path c@ to n ed-path 1+ ed-save-name n move
    s" .firth-save" ed-save-name n + zplace
    384 to mode ed-file-name ed-file-stat sys_stat, 0= if
        ed-file-stat 24 + l@ 511 and to mode
    then
    ed-save-name 193 384 sys_open, to fd
    fd 0< s" cannot create exclusive save file (.firth-save)" ?err
    fd mode sys_fchmod, to ior
    ior 0= if ed-buffer ed-length @ fd write-file to ior then
    ior 0= if fd sys_fsync, to ior then
    fd sys_close, ior or to ior
    ior 0= if ed-save-name ed-file-name sys_rename, to ior then
    ior if ed-save-name sys_unlink, drop s" file save failed; original file retained" errmsg! -2 throw then
    ed-revision @ ed-saved ! s" file written" ed-message ;

\ Grow the transcript without dropping previous commands or output.
: ed-log-reserve ( extra -- )
    {: | required capacity a :}
    ed-log-length @ + to required required ed-log-capacity @ <= if exit then
    ed-log-capacity @ 2* 65536 max to capacity
    begin capacity required < while capacity 2* to capacity repeat
    capacity allocate throw to a
    ed-log @ if ed-log @ a ed-log-length @ move ed-log @ free throw then
    a ed-log ! capacity ed-log-capacity ! ;

\ Append bytes to the full in-memory session transcript.
: ed-log+ ( a n -- )
    dup ed-log-reserve dup >r ed-log @ ed-log-length @ + swap move r> ed-log-length +! ;

\ Record a command before executing it; records are never discarded or overwritten.
: ed-record ( a n -- )
    {: | a n node :}
    to n to a n 56 + allocate throw to node node n 56 + erase
    ed-history-last @ node 8 + ! n node 24 + !
    1 ed-history-count +! ed-history-count @ node 16 + !
    ed-log-length @ node 32 + ! a node 56 + n move
    ed-history-last @ if node ed-history-last @ ! else node ed-history ! then
    node ed-history-last ! 0 ed-history-recall !
    ed-history-count @ unsigned-text ed-log+ s" > " ed-log+ a n ed-log+
    10 io-byte c! io-byte 1 ed-log+ ;

\ Find a command by its stable one-based history identifier.
: ed-record-find ( id -- node|0 )
    {: | id :}
    to id ed-history @ begin dup while dup 16 + @ id = if exit then @ repeat ;

\ Queue one exact recorded command for another execution and another history entry.
: ed-replay-one ( id -- )
    ed-record-find dup 0= s" history id does not exist" ?err
    dup ed-replay ! ed-replay-last ! ;

\ Queue an inclusive original history range; replay does not chase its new entries.
: ed-replay-range ( first last -- )
    {: | first last a b :}
    to last to first first last > s" reversed history range" ?err
    first ed-record-find to a last ed-record-find to b
    a 0= b 0= or s" history id does not exist" ?err
    a ed-replay ! b ed-replay-last ! ;

\ Test whether an editor command can be exported as one bounded quoted source line.
: ed-history-literal? ( node -- flag )
    {: node :} node 24 + @ 235 > if 0 exit then
    node 24 + @ 0 ?do node 56 + i + c@ dup 34 = swap 10 = or if 0 unloop exit then loop -1 ;

\ Encode a long or quoted editor command as short byte-store lines for exact replay.
: ed-history-bytes ( node fd -- )
    {: node fd :}
    node 24 + @ 0 ?do
        node 56 + i + c@ unsigned-text fd write-file throw
        s"  ed-line " fd write-file throw i unsigned-text fd write-file throw
        s"  + c!" fd write-file throw 10 io-byte c! io-byte 1 fd write-file throw
    loop
    s" ed-line " fd write-file throw node 24 + @ unsigned-text fd write-file throw
    s"  ed-ex-record" fd write-file throw ;

\ Export every command as replayable Firth source, retaining full 256-byte commands.
: ed-history-write ( a n -- )
    {: a n | fd node :} a n w/o create-file throw to fd ed-history @ to node
    begin node while
        node 48 + @ 1 = node ed-history-literal? 0= and if
            node fd ed-history-bytes
        else
            node 48 + @ 2 = if s" \ replay control: " fd write-file throw else
                node 48 + @ if
                    s" s" fd write-file throw 34 io-byte c! io-byte 1 fd write-file throw s"  " fd write-file throw
                then
            then
            node 56 + node 24 + @ fd write-file throw
            node 48 + @ 1 = if 34 io-byte c! io-byte 1 fd write-file throw s"  ed-ex-record" fd write-file throw then
        then
        10 io-byte c! io-byte 1 fd write-file throw node @ to node
    repeat fd close-file throw ;

\ Export the complete visible transcript, including diagnostics and replay entries.
: ed-transcript-write ( a n -- )
    {: | fd :}
    w/o create-file throw to fd ed-log @ ed-log-length @ fd write-file throw fd close-file throw ;

\ Supply a bounded source line to the next native input refill.
: ed-queue ( a n -- )
    dup 256 > s" REPL lines are limited to 256 bytes" ?err
    dup 1+ ed-ready ! ed-pending swap move ;

\ Recall a complete earlier command into the editable REPL line.
: ed-recall ( older -- )
    if ed-history-recall @ dup if dup 8 + @ ?dup if nip then else drop ed-history-last @ then
    else ed-history-recall @ dup if @ then then
    dup ed-history-recall ! dup if
        dup 48 + @ if 2 else 0 then ed-mode !
        dup 24 + @ dup ed-line-length ! dup ed-line-cursor !
        swap 56 + ed-line rot move
    else drop 0 ed-line-length ! 0 ed-line-cursor ! then ;

\ Optional frame action for automation and workspace extensions.
variable editor-frame

\ True while the native window is open.
variable ed-opened

\ Release the editor's graphics connection before copying the live process.
variable ed-fork-release

\ Recreate the parent's window after its child has received the released state.
variable ed-fork-restore
