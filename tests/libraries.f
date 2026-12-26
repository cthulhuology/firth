\ SwiftForth oracle for native curl, GGUF, SQLite, and FUSE packages.
\ Reuse the private recipe builder from tests/renderers.f.

\ Preserve the common parent while building independent package images.
create library-parent 512 allot

\ Keep the native test source outside the repository.
create library-driver 512 allot

\ Keep the FUSE header oracle library outside the repository.
create fuse-oracle-library 512 allot

\ Track the requested native test module while generating its driver.
0 value library-test-address

\ Length of the native test module name.
0 value library-test-length

\ Copy maintained native test source into the private driver's input stream.
: library-source ( a n -- )
    slurp over >r driver-file write-file throw r> free throw ;

\ Write a root constant for native fixture paths without assuming a username.
: library-root-line
    s" z" driver-file write-file throw 34 pad c! pad 1 driver-file write-file throw
    bl pad c! pad 1 driver-file write-file throw
    temp-name zcount driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw s"  constant test-root" driver-line
    s" " driver-line ;

\ Generate a native driver with optional imports from the FUSE C header oracle.
: library-driver-source ( test-a test-n fuse? -- )
    >r to library-test-length to library-test-address
    library-driver zcount w/o create-file throw to driver-file
    library-root-line
    r> if
        s" library oracle oracle.dll " driver-file write-file throw
        fuse-oracle-library zcount driver-file write-file throw s" " driver-line
        s" " driver-line
    then
    s" tests/library-common.f" library-source
    library-test-address library-test-length library-source
    driver-file close-file throw ;

\ Compile the independent layout/callback fixture against the installed headers.
: library-fuse-oracle
    s" /fuse-abi.so" fuse-oracle-library private-path
    0 to command-length s" cc -shared -fPIC $(pkg-config --cflags fuse3) -o " command+
    fuse-oracle-library zcount command+ s"  tests/fuse_abi.c" command+
    command command-length >shell 0<> abort" cannot compile FUSE header oracle" ;

\ Run the private native test driver, then clean-rebuild in that same process.
: library-run-test ( -- )
    renderer-image zcount image-b zplace
    s" /library-rebuilt" renderer-next private-path
    cli-input-name zcount w/o create-file throw to driver-file
    s" s" driver-file write-file throw 34 pad c! pad 1 driver-file write-file throw
    bl pad c! pad 1 driver-file write-file throw renderer-next zcount driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw s"  rebuild" driver-line
    driver-file close-file throw
    0 to extension-case-length s" s" extension-case+ 34 pad c! pad 1 extension-case+
    s"  " extension-case+ library-driver zcount extension-case+
    pad 1 extension-case+ s"  run" extension-case+
    extension-case extension-case-length 0 cli-run
    cli-error-name zcount slurp over >r s" unknown word:" search
    if 2drop r> free throw -1 abort" native library test contains unknown words" then
    2drop r> free throw
    renderer-image renderer-next identical-images
    s" /library-moved" image-moved private-path
    moved-image image-moved zcount image-b zplace
    extension-case extension-case-length 0 cli-run
    renderer-image renderer-next identical-images
    empty-stdin ;

\ Build one package and run its native regression file.
: library-check ( recipe-a recipe-n suffix-a suffix-n test-a test-n fuse? -- )
    >r 2>r
    library-parent zcount renderer-image zplace
    renderer-layer
    2r> r> library-driver-source library-run-test
    s" native library calls, moved image, and byte-identical rebuild after use" cli-pass ;

\ Verify all ports without networking, model downloads, or a filesystem mount.
: library-tests
    s" /library-recipe.f" renderer-recipe-name private-path
    s" /library-driver.f" library-driver private-path
    extension-image zcount renderer-image zplace
    s" firth-host.f" s" /library-host" renderer-layer
    renderer-image zcount library-parent zplace
    s" firth-curl.f" s" /library-curl" s" tests/curl.f" false library-check
    s" firth-gguf.f" s" /library-gguf" s" tests/gguf.f" false library-check
    s" firth-sqlite.f" s" /library-sqlite" s" tests/sqlite.f" false library-check
    library-fuse-oracle
    s" firth-fuse.f" s" /library-fuse" s" tests/fuse.f" true library-check
    s" /library-host" renderer-discard s" /library-curl" renderer-discard
    s" /library-gguf" renderer-discard s" /library-sqlite" renderer-discard
    s" /library-fuse" renderer-discard s" /library-rebuilt" renderer-discard
    s" /library-moved" renderer-discard s" /library-recipe.f" renderer-discard
    s" /library-driver.f" renderer-discard s" /fuse-abi.so" renderer-discard
    s" /fixture.gguf" renderer-discard s" /shard-00001-of-00002.gguf" renderer-discard
    s" /shard-00002-of-00002.gguf" renderer-discard
    s" /curl-source" renderer-discard s" /curl-copy" renderer-discard
    s" /curl-failed" renderer-discard ;

