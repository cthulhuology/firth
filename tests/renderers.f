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
    s\" ed-yield-pending @ . 184 debug-cell @ . cr ed-scheduler-off abort-trap\n44 . cr bye\n" cli-input-name fixture
    s" : spin begin again ; [ ['] ed-debug-filter to debug-filter ed-scheduler-on 1 ed-runtime-active ! spin"
    0 cli-run s\" 1 14 \n44 \n" cli-output-name contents= s" " cli-error-name contents=
    s" a quiet periodic pause recovers a nonterminating native word" cli-pass empty-stdin ;

\ Build and inspect the editor without requiring a display, GPU, or installed font.
: editor-tests
    s" firth-editor.f" s" /renderer-editor" renderer-layer
    renderer-image zcount image-b zplace
    s\" s\" tests/editor.f\" run" 0 cli-run
    s\" 565 editor regressions passed\n" cli-output-name contents= s" " cli-error-name contents=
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
    s" /editor-auto-job" renderer-discard
    s" /editor-document" renderer-discard editor-native-stops
    s" /editor-rebuilt" renderer-next private-path
    renderer-image renderer-next image-command 0<> abort" editor self-rebuild failed"
    renderer-image renderer-next identical-images s" editor rebuild is byte-identical" cli-pass
    image-moved zcount renderer-trash zplace s" /editor-moved" image-moved private-path
    moved-image image-moved zcount image-b zplace
    s\" s\" tests/editor.f\" run" 0 cli-run
    s\" 565 editor regressions passed\n" cli-output-name contents=
    s" editor runs at shifted ELF addresses" cli-pass editor-native-stops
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
    s" /renderer-raylib" renderer-discard s" /renderer-rdna" renderer-discard
    s" /renderer-haiku" renderer-discard s" /renderer-shady" renderer-discard
    s" /renderer-rebuilt" renderer-discard s" /renderer-recipe.f" renderer-discard ;

