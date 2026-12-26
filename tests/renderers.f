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
    s" Shady image rebuild is byte-identical" cli-pass
    s" /renderer-raylib" renderer-discard s" /renderer-rdna" renderer-discard
    s" /renderer-haiku" renderer-discard s" /renderer-shady" renderer-discard
    s" /renderer-rebuilt" renderer-discard s" /renderer-recipe.f" renderer-discard ;

