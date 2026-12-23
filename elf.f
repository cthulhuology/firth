
\ SwiftForth bootstrap image library for build.f and the oracle.
\ Packages the compiler, writes a dynamically linked ELF, and shares loader
\ metadata construction with native rebuilds through elf-layout.f.
include ansi.f
-1 to bootstrap-library
include bootstrap.f
ansi-host-controls

\ Bind the host libc mkdtemp function.
function: mkdtemp ( z -- a )

\ Bind the host libc chmod function.
function: chmod ( z mode -- n )

\ Bind the host libc unlink function.
function: unlink ( z -- n )

\ Bind the host libc rmdir function.
function: rmdir ( z -- n )

\ Report an unknown seed input token and exit with status 125.
def seed-error
    rax rax test, offset6 error #jle,
    rdi 2 #mov, rsi 'TIB [r13] mov, rcx IN> [r13] mov, rsi rcx add,
    rdx #IN [r13] mov, rax 1 #mov, syscall,
    rdi 125 #mov, rax 60 #mov, syscall,

\ Bootstrap constants become callable target constants, using the same source.
: oracle-constant ( n "name" -- )
    bl word count 'c fw-add
    0 [rbp] rax mov, rbp 8 #add, rax swap #mov, ret, ;

\ Create a shared host or target named constant.
: const oracle-constant ;
include const.f

\ Initialize the kernel-size state.
0 value kernel-size

\ Reserve storage for kernel-template.
create kernel-template 65536 allot

\ Reserve storage for header-template.
create header-template |PAGE| allot

\ Save the assembled kernel and initial runtime header.
: snapshot-kernel
    'c to kernel-size kernel-size 65536 > abort" seed kernel too large"
    'image kernel-template kernel-size move
    'HEADER header-template |PAGE| move ;
snapshot-kernel

\ Set the dictionary-image constant.
'image |CODE| pages + constant dictionary-image

\ Set the source-image constant.
'image |CODE| |DICT| + pages + constant source-image

\ Reserve storage for zero-page.
create zero-page |PAGE| allot zero-page |PAGE| erase

\ Look up a required word in the host target dictionary.
: target-xt ( a u -- xt ) fw-find 0= abort" missing target word" ;

\ Set the accept-xt constant.
s" accept" target-xt constant accept-xt

\ Set the quit-xt constant.
s" quit" target-xt constant quit-xt

\ Set the error-xt constant.
s" seed-error" target-xt constant error-xt

\ Read an entire file into newly allocated host memory.
: slurp ( a u -- a u )
    r/o bin open-file throw >r
    r@ file-size throw drop dup allocate throw swap
    2dup r@ read-file throw over <> abort" short source read"
    r> close-file throw ;

\ Cache the asm.f source for the compiler oracle.
s" asm.f" slurp 2constant assembler$

\ Cache the const.f source for the compiler oracle.
s" const.f" slurp 2constant constants$

\ Cache the core.f source for the compiler oracle.
s" core.f" slurp 2constant core$

\ Cache the alu.f source for the compiler oracle.
s" alu.f" slurp 2constant arithmetic$

\ Cache the syscall.f source for the compiler oracle.
s" syscall.f" slurp 2constant syscalls$

\ Cache the shared ELF metadata writer for native compilation.
s" elf-layout.f" slurp 2constant elf-writer$

\ Cache the native C call and libdl primitives.
s" libdl.f" slurp 2constant libdl$

\ Cache the image.f source for the compiler oracle.
s" image.f" slurp 2constant image-builder$

\ Cache the cli.f source for the compiler oracle.
s" cli.f" slurp 2constant cli$

\ Initialize the input-size state.
0 value input-size

\ Initialize the first-size state.
0 value first-size

\ Initialize the second-size state.
0 value second-size

\ Initialize the source-size state.
0 value source-size

\ Initialize the dictionary-size state.
0 value dictionary-size

\ Append bytes to the pending target source buffer.
: source+ ( a u -- ) dup >r source-image input-size + swap move r> input-size + to input-size ;

\ Append a newline to the pending target source buffer.
: newline 10 source-image input-size + c! input-size 1+ to input-size ;

\ Reset the pending source and input-buffer lengths.
: fresh 0 to input-size 0 to first-size 0 to second-size ;

\ Save the first input-buffer length.
: finish-input input-size to first-size ;

\ Prepare a single source buffer for the target kernel.
: plain fresh source+ finish-input ;

\ Append the assembler source to the pending input.
: assembler+ assembler$ source+ newline ;

\ Append the assembler, constants, and kernel sources.
: kernel+ assembler+ constants$ source+ newline core$ source+ newline ;

\ Prepare input that first compiles the target assembler.
: assembled fresh assembler+ source+ finish-input ;

\ Prepare input that first compiles the complete target kernel.
: rebuilt fresh kernel+ source+ finish-input ;

\ Append the oracle exit word to pending target input.
: target-done s"  test-done" source+ finish-input ;

\ Save the second input-buffer length.
: next-buffer input-size first-size - to second-size ;

\ Store a cell in the host copy of the target runtime header.
: header! ( n off -- ) 'HEADER + ! ;

\ Append a dictionary name to saved sources and return its offset.
: append-name ( a u -- off )
    source-size >r dup >r source-image source-size + swap move
    r> source-size + to source-size r> ;

\ Serialize the seed target dictionary and its pooled names.
: build-dictionary
    input-size to source-size
    dictionary-image 24 erase 24 to dictionary-size
    #fw 0 do
        i cells fw-xt + @ i cells fw-imm + @ if negate then
        dictionary-image dictionary-size + !
        i cells fw-len + @ dictionary-image dictionary-size + 8 + !
        i cells fw-name + @ i cells fw-len + @ append-name
        dictionary-image dictionary-size + 16 + !
        dictionary-size 24 + to dictionary-size
    loop ;

\ Initialize the first-reader state.
0 value first-reader

\ Initialize the final-reader state.
0 value final-reader

\ Initialize the build-source-size state.
0 value build-source-size

\ Initialize the warmup-size state.
0 value warmup-size

\ Restore the kernel and install the oracle input and exit hooks.
: prepare-image
    kernel-template 'image kernel-size move kernel-size to 'c
    header-template 'HEADER |PAGE| move
    build-dictionary
    'c to first-reader
    \ First read installs a terminal reader, then delegates to the kernel reader.
    build-source-size if
        rdx source-va build-source-size + #mov, 'TIB [r13] rdx mov,
        rax warmup-size #mov, #TIB [r13] rax mov,
        rcx rcx xor, >IN [r13] rcx mov, #IN [r13] rcx mov, IN> [r13] rcx mov,
        ret,
    else
        rdx 0 #mov, >ACCEPT [r13] rdx mov, accept-xt 'c 5 + - #jmp,
    then
    'c to final-reader
    build-source-size 0= if final-reader code-origin first-reader + 2 + ! then
    rax -8 [rbp] mov, rdi rax mov, rax 60 #mov, syscall,
    code-va 'c + 64 header!
    |CODE| pages #CODE header! |DICT| pages #DICT header! |SOURCE| pages #SOURCE header!
    dict-va dictionary-size + 112 header!
    hdr-va 88 header! |PAGE| 2 * 96 header!
    source-va 136 header!
    \ CLI input must follow the seed's pooled dictionary names as well as source.
    build-source-size if source-size else first-size then 144 header!
    dict-va dictionary-size + 24 - 152 header!
    |PAGE| 216 header! hdr-va |PAGE| + 224 header! 0 232 header!
    quit-xt 240 header! first-reader 248 header! error-xt 288 header!
    ds-va 304 header! rs-va |STACK| pages + 312 header!
    first-size 384 header! second-size 392 header! final-reader 400 header!
    build-source-size #BUILD-SOURCE header! ;

\ Reserve storage for temp-name.
create temp-name 256 allot

\ Reserve storage for target-name.
create target-name 512 allot

\ Reserve storage for command.
create command 1024 allot

\ Initialize the target-length state.
0 value target-length

\ Initialize the command-length state.
0 value command-length

\ Initialize the output-file state.
0 value output-file

\ Initialize the file-offset state.
0 value file-offset

\ Append bytes to the shell-command buffer.
: command+ ( a u -- ) dup >r command command-length + swap move r> command-length + to command-length ;

\ Create a private temporary directory for generated executables.
: setup-directory
    s" /tmp/firth-seed-XXXXXX" temp-name zplace
    temp-name mkdtemp 0= abort" cannot create test directory"
    temp-name zcount target-name zplace
    target-name zcount nip to target-length
    s" /target" target-name target-length + zplace
    target-name zcount nip to target-length ;

\ Remove generated oracle files and the temporary directory.
: cleanup
    target-name c@ if target-name unlink drop then
    temp-name c@ if temp-name rmdir drop then ;

\ Round a byte count up to a complete page.
: round-page |PAGE| 1- + |PAGE| / |PAGE| * ;

\ Initialize the segment-flags state.
0 value segment-flags

\ Initialize the segment-va state.
0 value segment-va

\ Initialize the segment-length state.
0 value segment-length

\ Initialize the segment-memory state.
0 value segment-memory

\ Initialize the segment-index state.
0 value segment-index

\ Write one load-segment header for the seed executable.
: segment-header ( flags va len memsz index -- )
    to segment-index to segment-memory to segment-length to segment-va to segment-flags
    1 segment-flags file-offset segment-va segment-length segment-memory |PAGE| segment-index phdr
    segment-length round-page file-offset + to file-offset ;

include elf-layout.f

\ Create the seed executable's ELF header and program headers.
: elf-header
    prologue |PAGE| erase
    $7f 0 c!! $45 1 c!! $4c 2 c!! $46 3 c!! 2 4 c!! 1 5 c!! 1 6 c!!
    2 16 h!! 62 18 h!! 1 20 w!! code-va s" start" target-xt + 24 x!! 64 32 x!!
    64 52 h!! 56 54 h!! #ELF-PHDRS 56 h!!
    |PAGE| to file-offset
    7 code-va 'c |CODE| pages 3 segment-header
    6 dict-va dictionary-size |DICT| pages 4 segment-header
    6 source-va source-size |SOURCE| pages 5 segment-header
    6 ds-va 0 |STACK| pages 6 segment-header
    6 rs-va 0 |STACK| pages 7 segment-header
    7 hdr-va |PAGE| |DATA| pages 8 segment-header
    prologue code-va hdr-va elf-dynamic ;

\ Write bytes followed by zero padding to the next page.
: write-padded ( a u -- )
    dup >r output-file write-file throw
    r@ round-page r> - zero-page swap output-file write-file throw ;

\ Write the executable headers, code, dictionary, and sources.
: write-image
    prepare-image elf-header
    target-name zcount w/o bin create-file throw to output-file
    prologue |PAGE| output-file write-file throw
    'image 'c write-padded
    dictionary-image dictionary-size write-padded
    source-image source-size write-padded
    'HEADER |PAGE| write-padded
    output-file close-file throw
    target-name 448 chmod 0<> abort" cannot make image executable" ;

\ Run the generated executable and return its process status.
: run-image ( -- status )
    0 to command-length s" timeout 3 " command+
    target-name target-length command+
    command command-length >shell ;

\ Canonical source package followed by the seed's one-time warmup input.
: compiler-input
    fresh s" \ file: const.f" source+ newline constants$ source+ newline
    s" \ file: core.f" source+ newline core$ source+ newline
    s" \ file: asm.f" source+ newline assembler+
    s" \ file: alu.f" source+ newline arithmetic$ source+ newline
    s" \ file: syscall.f" source+ newline syscalls$ source+ newline
    s" \ file: libdl.f" source+ newline libdl$ source+ newline
    s" \ file: elf-layout.f" source+ newline elf-writer$ source+ newline
    s" \ file: image.f" source+ newline image-builder$ source+ newline
    s" \ file: cli.f" source+ newline cli$ source+ newline
    s" build-finish" source+ newline input-size to build-source-size
    assembler+ syscalls$ source+ newline libdl$ source+ newline
    elf-writer$ source+ newline image-builder$ source+ newline cli$ source+ newline
    s" main" source+ newline input-size build-source-size - to warmup-size finish-input ;

\ The generated process receives Firth source as its arguments.
: command-char ( c -- ) pad c! pad 1 command+ ;

\ Append Firth source that rebuilds into the requested output path.
: rebuild-arguments ( output-z -- )
    s"  's" command+ 34 command-char bl command-char zcount command+
    34 command-char s"  rebuild'" command+ ;
