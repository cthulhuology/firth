\ SwiftForth oracle for the shared RDNA extraction and the complete Shady port.
\ Build every layer in the private image-test directory; no GPU is required.

\ Track the current renderer image without overwriting repository executables.
create renderer-image 512 allot

\ Track the next renderer image or its independent self-rebuild.
create renderer-next 512 allot

\ Track a recipe whose output path is private to this oracle run.
create renderer-recipe-name 512 allot

\ Keep a recipe line while replacing its final rebuild destination.
create renderer-line 256 allot

\ Open recipe descriptor during generation of the private recipe.
0 value renderer-input

\ Hold a private filename while removing generated oracle artifacts.
create renderer-trash 512 allot

\ Remove one known oracle artifact without touching repository files.
: renderer-discard ( suffix-a suffix-n -- )
    renderer-trash private-path renderer-trash unlink drop ;

\ Write a recipe with its existing module order and a private output filename.
: renderer-recipe ( a u -- )
    r/o open-file throw to renderer-input
    renderer-recipe-name zcount w/o create-file throw to driver-file
    begin
        renderer-line 256 renderer-input read-line throw
    while
        renderer-line swap 2dup s"  rebuild" search nip nip 0= if
            driver-line
        else
            2drop
        then
    repeat
    drop renderer-input close-file throw
    s" s" driver-file write-file throw 34 pad c! pad 1 driver-file write-file throw
    bl pad c! pad 1 driver-file write-file throw renderer-next zcount driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw s"  rebuild" driver-line
    driver-file close-file throw ;

\ Stage one normal packaging recipe and execute it in the current image.
: renderer-layer ( recipe-a recipe-u suffix-a suffix-u -- )
    renderer-next private-path renderer-recipe
    0 to command-length s" timeout 15 " command+ renderer-image zcount command+
    s"  's" command+ 34 command-char bl command-char
    renderer-recipe-name zcount command+ 34 command-char s"  run' </dev/null" command+
    command command-length >shell 0<> abort" renderer layer failed"
    renderer-next zcount renderer-image zplace ;

\ Verify watch stops, breakpoint priority, and quiet scheduler recovery without a window.
: editor-native-stops
    s\" wx @ . ed-watch-hit @ . cr ed-continue\nwx @ . ed-watch-hit @ . cr ed-continue\ncont\n" cli-input-name fixture
    s" variable wx : change-data 1 wx ! 2 wx ! ; [ wx cell ed-watch drop ['] ed-debug-filter to debug-filter 777 ['] change-data watch-run . cr bye"
    0 cli-run 3 developer-stops s" 1 1 " developer-contains s" 2 1 " developer-contains
    s" 777 " developer-contains s" " cli-error-name contents=
    s" native change watches stop after each write and retain the program stack" cli-pass
    s\" ed-watch-hit @ . cr ed-continue\ned-watch-hit @ . cr ed-continue\ncont\n" cli-input-name fixture
    s" variable wx : change-data 1 wx ! ; [ break change-data wx cell ed-watch drop ['] ed-debug-filter to debug-filter 888 ['] change-data watch-run . cr bye"
    0 cli-run 3 developer-stops s" <change-data>" developer-contains
    s" 0 " developer-contains s" 1 " developer-contains s" 888 " developer-contains
    s" breakpoints take priority over automatic watch tracing" cli-pass
    s\" ed-watch-hit @ . ed-watch-access 8 + @ . ed-watch-access 16 + @ . cr ed-continue\ncont\n" cli-input-name fixture
    s" variable wx : read-data wx @ drop ; [ wx cell ed-watch drop 2 0 ed-watch-mode! ['] ed-debug-filter to debug-filter 777 ['] read-data watch-run . cr bye"
    0 cli-run 2 developer-stops s" 1 1 0 " developer-contains s" 777 " developer-contains
    s" " cli-error-name contents= s" read watches report completed reads and preserve the native stack" cli-pass
    s\" ed-watch-hit @ . ed-watch-access 8 + @ . ed-watch-access 16 + @ . wx @ . cr ed-continue\ncont\n" cli-input-name fixture
    s" variable wx : same-data 0 wx ! ; [ wx cell ed-watch drop 4 0 ed-watch-mode! ['] ed-debug-filter to debug-filter 888 ['] same-data watch-run . cr bye"
    0 cli-run 2 developer-stops s" 1 0 1 0 " developer-contains s" 888 " developer-contains
    s" " cli-error-name contents= s" write watches stop on identical writes and retain access counters" cli-pass
    s\" ed-watch-hit @ . dw-big 1000 + c@ . cr ed-continue\ncont\n" cli-input-name fixture
    s\" create dw-big 1024 allot : dw-touch 91 dw-big 1000 + c! ; [ s\" watch dw-big\" ed-ex ['] ed-debug-filter to debug-filter 999 ['] dw-touch watch-run depth . . cr bye"
    0 cli-run 2 developer-stops s" 1 91 " developer-contains s" 1 999 " developer-contains
    s" " cli-error-name contents= s" named allocation watches detect writes beyond byte 256" cli-pass
    s\" ed-yield-pending @ . 184 debug-cell @ . cr ed-scheduler-off abort-trap\n44 . cr bye\n" cli-input-name fixture
    s" : spin begin again ; [ ['] ed-debug-filter to debug-filter ed-scheduler-on 1 ed-runtime-active ! spin"
    0 cli-run s\" 1 14 \n44 \n" cli-output-name contents= s" " cli-error-name contents=
    s" a quiet periodic pause recovers a nonterminating native word" cli-pass empty-stdin ;

\ Check real instruction stepping, repeated source words, and preserved edited documents.
: editor-execution-stops
    s\" es-root-check ed-step\nes-leaf-check ed-continue\nes-second-check ed-continue\n" cli-input-name fixture
    s\" s\" tests/editor-execution.f\" run" 0 cli-run
    3 developer-stops s" execution view passed" developer-contains s" " cli-error-name contents=
    s" stopped source/see panes follow calls, repeated tokens, dirty revisions, and preserved stacks" cli-pass empty-stdin ;

\ Verify named allocations, volatile save semantics, and source-rebuilt data dictionaries.
: editor-data-tests
    empty-stdin s\" s\" tests/editor-data.f\" run" 0 cli-run
    s\" named data dictionary passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" data dictionary names, flags, extents, named watches, and source navigation" cli-pass
    s" /editor-data-saved" renderer-next private-path
    0 to extension-case-length s\" s\" " extension-case+
    renderer-next zcount extension-case+ s\" \" dd-save bye\n" extension-case+
    extension-case extension-case-length cli-input-name fixture
    s\" s\" tests/editor-data.f\" run" 0 cli-run
    s\" named data dictionary passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" save accepts named volatile allocations and clears heap-backed inspector state" cli-pass
    renderer-next zcount image-b zplace
    empty-stdin
    s\" dd-buffer 1000 + c@ 0= require dd-ordinary 77 = require s\" dd-buffer\" ed-data-find 24 + @ 2 and require s\" named data saved\" type cr bye"
    0 cli-run s\" named data saved\n" cli-output-name contents= s" " cli-error-name contents=
    s" saved images retain data names and volatile flags while zeroing watched buffer contents" cli-pass
    s" /editor-data-saved" renderer-discard
    renderer-image zcount image-b zplace
    s" /editor-data-image" renderer-next private-path
    0 to extension-case-length s\" s\" tests/editor-data-image.f\" extend s\" " extension-case+
    renderer-next zcount extension-case+ s\" \" rebuild" extension-case+
    empty-stdin extension-case extension-case-length 0 cli-run
    s" " cli-error-name contents= s" data-volatile annotations compile in a native rebuild" cli-pass
    renderer-next zcount image-b zplace
    s\" s\" data-image-volatile\" ed-data-find dup 16 + @ 1024 = require 24 + @ 3 = require data-image-ordinary 77 = require s\" data index rebuilt\" type cr bye"
    0 cli-run s\" data index rebuilt\n" cli-output-name contents= s" " cli-error-name contents=
    s" rebuilt images recreate named allocation extents and metadata" cli-pass
    s" /editor-data-rebuilt" renderer-next private-path
    image-b renderer-next image-command 0<> abort" data dictionary rebuild failed"
    image-b renderer-next identical-images s" data dictionary rebuild is byte-identical" cli-pass
    renderer-image zcount image-b zplace
    s" /editor-data-image" renderer-discard s" /editor-data-rebuilt" renderer-discard ;

\ Build and inspect the editor without requiring a display, GPU, or installed font.
: editor-tests
    s" firth-editor.f" s" /renderer-editor" renderer-layer
    renderer-image zcount image-b zplace
    s\" s\" tests/editor.f\" run" 0 cli-run
    s\" 581 editor regressions passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" editor document, undo/redo, search, replay, bounds, and memory classification" cli-pass
    s" /editor-document" renderer-next private-path
    0 to extension-case-length s\" s\" " extension-case+
    renderer-next zcount extension-case+ s\" \" editor-io-tests\n" extension-case+
    extension-case extension-case-length cli-input-name fixture
    s\" s\" tests/editor-io.f\" run" 0 cli-run
    s\" editor file and journal I/O passed\n7 \n" cli-output-name contents=
    s" " cli-error-name contents= s" atomic document saving and exported command replay" cli-pass
    s" /editor-auto-job" renderer-next private-path
    0 to extension-case-length s" s" extension-case+ 34 pad c! pad 1 extension-case+
    s"  " extension-case+ renderer-next zcount extension-case+ 34 pad c! pad 1 extension-case+
    s"  editor-auto-tests" extension-case+ 10 pad c! pad 1 extension-case+
    s" ea-live 42 = require ea-effect @ 1 = require ea-native-complete" extension-case+ 10 pad c! pad 1 extension-case+
    s" 0 ed-focus ! ed-focus-repl ed-evaluating @ 0= require" extension-case+ 10 pad c! pad 1 extension-case+
    s" 1 ed-system-buffer ! ed-checkpoint ed-length @ ed-cursor ! s" extension-case+ 34 pad c! pad 1 extension-case+
    s"  : ea-next 17 ;" extension-case+ 34 pad c! pad 1 extension-case+
    s"  ed-insert 0 ed-focus ! ed-focus-repl ea-run-job" extension-case+ 10 pad c! pad 1 extension-case+
    s" ea-next 17 = require ea-effect @ 1 = require ea-native-complete" extension-case+ 10 pad c! pad 1 extension-case+
    s" ed-document-id @ ea-locate-document ! 1 ed-opened ! ['] ed-output to cli-writer" extension-case+ 10 pad c! pad 1 extension-case+
    s" locate ea-next" extension-case+ 10 pad c! pad 1 extension-case+
    s" 0 ed-opened ! 0 to cli-writer ed-dirty? require ed-document-id @ ea-locate-document @ = require" extension-case+ 10 pad c! pad 1 extension-case+
    s" ed-status ed-counted s" extension-case+ 34 pad c! pad 1 extension-case+ s"  Definition: ea-next" extension-case+
    34 pad c! pad 1 extension-case+ s"  compare 0= require" extension-case+ 10 pad c! pad 1 extension-case+
    s" s" extension-case+ 34 pad c! pad 1 extension-case+ s"  automatic compilation passed" extension-case+
    34 pad c! pad 1 extension-case+ s"  type cr bye" extension-case+ 10 pad c! pad 1 extension-case+
    extension-case extension-case-length cli-input-name fixture
    s\" s\" tests/editor-auto.f\" run" 0 cli-run
    s\" automatic compilation passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" context switches compile new words once and skip unchanged system effects" cli-pass
    empty-stdin s\" s\" tests/editor-locate.f\" run" 0 cli-run
    s\" live source navigation passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" live locate preserves unsaved source, stacks, and the REPL on navigation errors" cli-pass
    empty-stdin s\" s\" tests/editor-debugger.f\" run" 0 cli-run
    s\" debugger controls passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" clickable breakpoints, data ownership, pointer following, watches, and graph edges" cli-pass
    empty-stdin s\" s\" tests/editor-graph.f\" run" 0 cli-run
    s\" word mirrors passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" spatial source objects preserve expansion, camera transforms, dragging, recursive edges, and data identity" cli-pass
    empty-stdin s\" s\" tests/editor-watch-view.f\" run" 0 cli-run
    s\" live watches passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" watch lists refresh live cells and regions without consuming snapshots or changing counters" cli-pass
    empty-stdin s\" s\" tests/editor-transcript.f\" run" 0 cli-run
    s\" transcript clearing passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" transcript clearing preserves archived output, history, replay, and reflow" cli-pass
    empty-stdin s\" s\" tests/editor-shell.f\" run" 0 cli-run
    s\" editor shell capture passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" editor shell captures stdout and stderr, large output, status, and full floating stacks" cli-pass
    empty-stdin s\" s\" tests/editor-fork.f\" run" 0 cli-run
    s\" live-image fork blocks passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" live-image fork blocks isolate state, capture output, preserve stacks, and reap children" cli-pass
    editor-data-tests
    s" /editor-auto-job" renderer-discard
    s" /editor-document" renderer-discard editor-native-stops editor-execution-stops
    s" /editor-rebuilt" renderer-next private-path
    renderer-image renderer-next image-command 0<> abort" editor self-rebuild failed"
    renderer-image renderer-next identical-images s" editor rebuild is byte-identical" cli-pass
    image-moved zcount renderer-trash zplace s" /editor-moved" image-moved private-path
    moved-image image-moved zcount image-b zplace
    s\" s\" tests/editor.f\" run" 0 cli-run
    s\" 581 editor regressions passed\n" cli-output-name contents=
    s" editor runs at shifted ELF addresses" cli-pass editor-native-stops editor-execution-stops
    empty-stdin s\" s\" tests/editor-data.f\" run" 0 cli-run
    s\" named data dictionary passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" data dictionary and volatile flags work at shifted addresses" cli-pass
    empty-stdin s\" s\" tests/editor-graph.f\" run" 0 cli-run
    s\" word mirrors passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" source-reference mirrors work at shifted addresses" cli-pass
    empty-stdin s\" s\" tests/editor-watch-view.f\" run" 0 cli-run
    s\" live watches passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" live watch values and control rows work at shifted addresses" cli-pass
    empty-stdin s\" s\" tests/editor-transcript.f\" run" 0 cli-run
    s\" transcript clearing passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" transcript clearing works at shifted addresses" cli-pass
    empty-stdin s\" s\" tests/editor-shell.f\" run" 0 cli-run
    s\" editor shell capture passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" shell capture works at shifted addresses" cli-pass
    empty-stdin s\" s\" tests/editor-fork.f\" run" 0 cli-run
    s\" live-image fork blocks passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" fork blocks and FFI cache validation work at shifted addresses" cli-pass
    image-moved renderer-next image-command 0<> abort" moved editor rebuild failed"
    renderer-image renderer-next identical-images s" shifted editor rebuild is byte-identical" cli-pass
    image-moved unlink drop renderer-trash zcount image-moved zplace
    s" /renderer-editor" renderer-discard s" /editor-rebuilt" renderer-discard ;

\ Build the extraction and run native regressions through a fresh process.
: renderer-tests
    s" /renderer-recipe.f" renderer-recipe-name private-path
    extension-image zcount renderer-image zplace
    s" firth-raylib.f" s" /renderer-raylib" renderer-layer
    s" firth-rdna.f" s" /renderer-rdna" renderer-layer
    renderer-image zcount image-b zplace
    s" flow-reset flow-targets @ -1 = require build-kernel" 0 cli-run
    s\" unknown word: build-kernel\n" cli-error-name contents=
    s" compile-native-haiku" 0 cli-run
    s\" unknown word: compile-native-haiku\n" cli-error-name contents=
    s" shared RDNA image excludes haiku and Shady frontends" cli-pass
    s" firth-gguf-rdna.f" s" /renderer-gguf-rdna" renderer-layer
    s" firth-rdna-compute.f" s" /renderer-compute" renderer-layer
    s" tests/compute-package.f" s" /renderer-compute-tests" renderer-layer
    renderer-image zcount image-b zplace
    s" compute-regressions bye" 0 cli-run
    s\" compute host regressions passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" reusable compute emits all tensor kernels and preserves host compatibility" cli-pass
    s" /renderer-rdna" renderer-image private-path
    s" firth-haiku-rdna.f" s" /renderer-haiku" renderer-layer
    s" firth-shady.f" s" /renderer-shady" renderer-layer
    renderer-image zcount image-b zplace
    s\" s\" tests/shady.f\" run" 0 cli-run
    s\" 1 shady regressions passed\n" cli-output-name contents=
    s" " cli-error-name contents=
    s" CPU coverage, atlas packing, grid layout, branches, and kernel emission" cli-pass
    s" /renderer-rebuilt" renderer-next private-path
    renderer-image renderer-next image-command 0<> abort" renderer self-rebuild failed"
    renderer-image renderer-next identical-images
    s" Shady image rebuild is byte-identical" cli-pass editor-tests
    s" /renderer-shady" renderer-image private-path
    s" firth-editor.f" s" /renderer-editor-llm-base" renderer-layer
    s" tests/editor-llm-package.f" s" /renderer-editor-llm-exit" renderer-layer
    renderer-image zcount image-b zplace
    s\" s\" tests/editor-llm-exit.f\" run" 0 cli-run
    s" " cli-output-name contents= s" " cli-error-name contents=
    s" combined editor shutdown terminates foreign worker threads" cli-pass
    s" /renderer-editor-llm-base" renderer-image private-path
    s" tests/editor-chat-package.f" s" /renderer-editor-chat" renderer-layer
    renderer-image zcount image-b zplace
    s\" s\" tests/editor-chat.f\" run" 0 cli-run
    s\" editor chat service regressions passed\n" cli-output-name contents= s" " cli-error-name contents=
    s" editor chat refresh, cancellation, callback cleanup and floating state" cli-pass
    s" /renderer-editor-chat" renderer-discard
    s" /renderer-raylib" renderer-discard s" /renderer-rdna" renderer-discard
    s" /renderer-haiku" renderer-discard s" /renderer-shady" renderer-discard
    s" /renderer-gguf-rdna" renderer-discard s" /renderer-compute" renderer-discard
    s" /renderer-editor-llm-base" renderer-discard
    s" /renderer-editor-llm-exit" renderer-discard
    s" /renderer-compute-tests" renderer-discard
    s" /renderer-rebuilt" renderer-discard s" /renderer-recipe.f" renderer-discard ;

