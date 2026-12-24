
\ SwiftForth oracle for live image development; included by the extension suite.
\ Track the first saved live image.
create snapshot-first 512 allot

\ Track an independently saved successor image.
create snapshot-second 512 allot

\ Track the second output of an unchanged live save.
create snapshot-third 512 allot

\ Preserve the original compiler path while executing saved live images.
create snapshot-parent 512 allot

\ Track the saved ELF while independently reading its source and dictionary.
0 value snapshot-elf

\ Track the source segment's file bytes in the oracle.
0 value snapshot-source

\ Track the next dictionary record inspected by the oracle.
0 value snapshot-entry

\ Track the exclusive dictionary record boundary.
0 value snapshot-end

\ Count source newlines before a saved dictionary name, independently of native locate.
: snapshot-line-number ( path-z -- line )
    zcount slurp drop to snapshot-elf
    snapshot-elf 64 + 5 56 * + 8 + @ snapshot-elf + to snapshot-source
    snapshot-elf 64 + 4 56 * + dup 8 + @ snapshot-elf +
    swap 32 + @ over + to snapshot-end 24 + to snapshot-entry
    begin snapshot-entry snapshot-end < while
        snapshot-entry 16 + @ snapshot-source + snapshot-entry 8 + @ s" live-answer" compare 0= if
            1 snapshot-entry 16 + @ 0 ?do snapshot-source i + c@ 10 = if 1+ then loop
            snapshot-elf free throw exit
        then snapshot-entry 24 + to snapshot-entry
    repeat snapshot-elf free throw -1 abort" live dictionary name missing" ;

\ Build one counted-path save command without shell quoting or replaying source.
: snapshot-save-source ( path-z -- )
    0 to extension-case-length s\" s\" " extension-case+
    zcount extension-case+ s\" \" save" extension-case+ ;

\ Write a save command as a line of native input.
: snapshot-save-line ( path-z -- ) snapshot-save-source extension-case extension-case-length driver-line ;

\ Verify live dictionary, source, ordinary data, volatile ranges, and independent restarts.
: snapshot-tests
    s" /live-first" snapshot-first private-path s" /live-second" snapshot-second private-path
    s" /live-third" snapshot-third private-path image-b zcount snapshot-parent zplace
    cli-input-name zcount w/o create-file throw to driver-file
    s" " driver-line s" \ Documentation belongs to this live definition." driver-line
    s" \ Retain both comment lines in the executable's source segment." driver-line
    s" : live-answer" driver-line s"     42 ;" driver-line
    s" " driver-line s" \ Preserve initialized mutable application data." driver-line
    s" 7 value live-counter" driver-line s" " driver-line
    s" \ Preserve ordinary memory and pointers within the live image." driver-line
    s" create live-memory 16 allot" driver-line s" " driver-line
    s" 123 live-memory ! live-memory live-memory 8 + !" driver-line
    s" " driver-line s" \ Preserve floating data without preserving libc caches." driver-line
    s" fvariable live-float" driver-line s" " driver-line s" 42.5 live-float f!" driver-line
    s" " driver-line s" \ Clear process-local ranges even across output-page boundaries." driver-line
    s" create live-volatile 5000 allot" driver-line s" " driver-line
    s" 111 live-volatile ! 222 live-volatile 4992 + ! live-volatile 5000 volatile" driver-line
    s" " driver-line s" \ Compile a runtime C wrapper whose cache must be fresh after saving." driver-line
    s" function: negative ( -- i )" driver-line s" " driver-line
    s" 20 22 add . negative . 6.5 f. 11 22" driver-line
    s" break live-answer" driver-line snapshot-first snapshot-save-line
    s" live-volatile @ . breaks" driver-line
    s" unbreak live-answer" driver-line s" 888 . bye" driver-line
    driver-file close-file throw s" " 0 cli-run
    s" 42 -7 6.5 " developer-contains s" 111 " developer-contains s" <live-answer>" developer-contains
    s" 888 " developer-contains s" live save returns with process state and breakpoints intact" cli-pass
    snapshot-first zcount 10 -1 elf-layout s" live image contains valid ELF and fresh loader imports" cli-pass
    snapshot-first zcount image-b zplace empty-stdin
    s" depth . fdepth . live-answer . live-counter . live-memory @ . live-memory 8 + @ live-memory = . live-float f@ f. live-volatile @ . live-volatile 4992 + @ . negative . 20 22 add ."
    s" 0 0 42 7 123 -1 42.5 0 0 -7 42 "
    s" saved definitions, data, pointers, floats, and FFI work with fresh stacks" extension-text-check
    s" locate live-answer" 0 cli-run
    s" Documentation belongs to this live definition." developer-contains
    s" Retain both comment lines" developer-contains s"     42 ;" developer-contains
    snapshot-first snapshot-line-number 0 <# #s #> developer-expected place
    s" line " pad place developer-expected count pad developer-append s"  " pad developer-append
    pad count developer-contains s" locate uses the saved source segment's exact internal line number" cli-pass
    s" 99 to live-counter live-counter ." s" 99 " s" saved mutable values remain writable" extension-text-check
    cli-input-name zcount w/o create-file throw to driver-file
    s\" s\" live-answer\" dev-find 16 + @ source-origin + 76 swap c!" driver-line
    s" 99 to live-counter Live-answer ." driver-line snapshot-second snapshot-save-line
    s" bye" driver-line driver-file close-file throw s" " 0 cli-run s" 42 " cli-output-name contents=
    snapshot-second zcount image-b zplace empty-stdin
    s" Live-answer . live-counter ." s" 42 99 "
    s" edits to dictionary names in retained source and changed values survive another save" extension-text-check
    snapshot-first zcount image-b zplace
    cli-input-name zcount w/o create-file throw to driver-file
    snapshot-second snapshot-save-source extension-case extension-case-length driver-file write-file throw
    s"  " driver-file write-file throw snapshot-third snapshot-save-line
    s" 42 . bye" driver-line driver-file close-file throw s" " 0 cli-run
    s" 42 " cli-output-name contents= snapshot-second snapshot-third identical-images
    s" unchanged live state saves byte-identically to two destinations" cli-pass
    snapshot-second zcount image-b zplace empty-stdin
    s" live-answer . live-counter . negative . 20 22 add ." s" 42 7 -7 42 "
    s" a second saved generation retains the live dictionary without replaying commands" extension-text-check
    snapshot-second snapshot-third image-command 0<> abort" clean rebuild of live image failed"
    snapshot-third extension-bound identical-images
    s" a saved live image still cleanly recompiles its canonical source package" cli-pass
    snapshot-parent zcount image-b zplace snapshot-first unlink drop snapshot-second unlink drop snapshot-third unlink drop ;
