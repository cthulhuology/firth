
\ Run from the repository root: sf build.f
\ SwiftForth writes seed A. A compiles the base compiler and CLI into firth-kernel.
include elf.f

\ Reserve storage for build-image.
create build-image 512 allot

\ Initialize the built-buffer state.
0 value built-buffer

\ Initialize the built-length state.
0 value built-length

\ Remove the temporary compiler and oracle working directory.
: build-cleanup
    build-image c@ if build-image unlink drop then cleanup ;

\ Build seed A, run A to compile the kernel, and verify the executable.
: build-main
    setup-directory compiler-input write-image
    temp-name zcount build-image zplace
    s" /compiler" build-image zcount nip build-image + zplace
    0 to command-length s" timeout 15 " command+ target-name zcount command+
    build-image rebuild-arguments
    command command-length >shell 0<> abort" seed failed to compile firth"
    0 to command-length s" timeout 3 " command+ build-image zcount command+
    s"  selftest bye" command+
    command command-length >shell 0<> abort" firth self-test failed"
    build-image zcount slurp to built-length to built-buffer
    bootstrap-output w/o bin create-file throw to output-file
    built-buffer built-length output-file write-file throw
    output-file close-file throw built-buffer free throw
    bootstrap-output pad zplace pad 448 chmod 0<> abort" cannot make firth executable"
    cr s" built " type bootstrap-output type cr ;
' build-main catch build-cleanup throw
bye
