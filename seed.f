\ Shared SwiftForth seed generation for build.f and the oracle.
include ansi.f
-1 to bootstrap-library
include bootstrap.f
ansi-host-controls

function: mkdtemp ( z -- a )
function: chmod ( z mode -- n )
function: unlink ( z -- n )
function: rmdir ( z -- n )

def seed-error
    rax rax test, offset6 error #jle,
    rdi 2 #mov, rsi 'TIB [r13] mov, rcx IN> [r13] mov, rsi rcx add,
    rdx #IN [r13] mov, rax 1 #mov, syscall,
    rdi 125 #mov, rax 60 #mov, syscall,

\ Bootstrap constants become callable target constants, using the same source.
: oracle-constant ( n "name" -- )
    bl word count 'c fw-add
    0 [rbp] rax mov, rbp 8 #add, rax swap #mov, ret, ;
: const oracle-constant ;
include const.f

0 value kernel-size
create kernel-template 65536 allot
create header-template |PAGE| allot
: snapshot-kernel
    'c to kernel-size kernel-size 65536 > abort" seed kernel too large"
    'image kernel-template kernel-size move
    'HEADER header-template |PAGE| move ;
snapshot-kernel
'image |CODE| pages + constant dictionary-image
'image |CODE| |DICT| + pages + constant source-image
create zero-page |PAGE| allot zero-page |PAGE| erase

: target-xt ( a u -- xt ) fw-find 0= abort" missing target word" ;
s" accept" target-xt constant accept-xt
s" quit" target-xt constant quit-xt
s" seed-error" target-xt constant error-xt

: slurp ( a u -- a u )
    r/o bin open-file throw >r
    r@ file-size throw drop dup allocate throw swap
    2dup r@ read-file throw over <> abort" short source read"
    r> close-file throw ;
s" asm.f" slurp 2constant assembler$
s" const.f" slurp 2constant constants$
s" core.f" slurp 2constant core$
s" alu.f" slurp 2constant arithmetic$
s" syscall.f" slurp 2constant syscalls$
s" image.f" slurp 2constant image-builder$
s" cli.f" slurp 2constant cli$

0 value input-size
0 value first-size
0 value second-size
0 value source-size
0 value dictionary-size
: source+ ( a u -- ) dup >r source-image input-size + swap move r> input-size + to input-size ;
: newline 10 source-image input-size + c! input-size 1+ to input-size ;
: fresh 0 to input-size 0 to first-size 0 to second-size ;
: finish-input input-size to first-size ;
: plain fresh source+ finish-input ;
: assembler+ assembler$ source+ newline ;
: kernel+ assembler+ constants$ source+ newline core$ source+ newline ;
: assembled fresh assembler+ source+ finish-input ;
: rebuilt fresh kernel+ source+ finish-input ;
: target-done s"  test-done" source+ finish-input ;
: next-buffer input-size first-size - to second-size ;

: header! ( n off -- ) 'HEADER + ! ;
: append-name ( a u -- off )
    source-size >r dup >r source-image source-size + swap move
    r> source-size + to source-size r> ;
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

0 value first-reader
0 value final-reader
0 value build-source-size
0 value warmup-size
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
    source-va 136 header! first-size 144 header!
    dict-va dictionary-size + 24 - 152 header!
    |PAGE| 216 header! hdr-va |PAGE| + 224 header! 0 232 header!
    quit-xt 240 header! first-reader 248 header! error-xt 288 header!
    ds-va 304 header! rs-va |STACK| pages + 312 header!
    first-size 384 header! second-size 392 header! final-reader 400 header!
    build-source-size #BUILD-SOURCE header! ;

create temp-name 256 allot
create target-name 512 allot
create command 1024 allot
0 value target-length
0 value command-length
0 value output-file
0 value file-offset
: command+ ( a u -- ) dup >r command command-length + swap move r> command-length + to command-length ;
: setup-directory
    s" /tmp/firth-seed-XXXXXX" temp-name zplace
    temp-name mkdtemp 0= abort" cannot create test directory"
    temp-name zcount target-name zplace
    target-name zcount nip to target-length
    s" /target" target-name target-length + zplace
    target-name zcount nip to target-length ;
: cleanup
    target-name c@ if target-name unlink drop then
    temp-name c@ if temp-name rmdir drop then ;
: round-page |PAGE| 1- + |PAGE| / |PAGE| * ;
0 value segment-flags
0 value segment-va
0 value segment-length
0 value segment-memory
0 value segment-index
: segment-header ( flags va len memsz index -- )
    to segment-index to segment-memory to segment-length to segment-va to segment-flags
    1 segment-flags file-offset segment-va segment-length segment-memory |PAGE| segment-index phdr
    segment-length round-page file-offset + to file-offset ;
: elf-header
    prologue |PAGE| erase
    $7f 0 c!! $45 1 c!! $4c 2 c!! $46 3 c!! 2 4 c!! 1 5 c!! 1 6 c!!
    2 16 h!! 62 18 h!! 1 20 w!! code-va 24 x!! 64 32 x!!
    64 52 h!! 56 54 h!! 6 56 h!!
    |PAGE| to file-offset
    7 code-va 'c |CODE| pages 0 segment-header
    6 dict-va dictionary-size |DICT| pages 1 segment-header
    6 source-va source-size |SOURCE| pages 2 segment-header
    6 ds-va 0 |STACK| pages 3 segment-header
    6 rs-va 0 |STACK| pages 4 segment-header
    7 hdr-va |PAGE| |DATA| pages 5 segment-header ;
: write-padded ( a u -- )
    dup >r output-file write-file throw
    r@ round-page r> - zero-page swap output-file write-file throw ;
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
: run-image ( -- status )
    0 to command-length s" timeout 3 " command+
    target-name target-length command+
    command command-length >shell ;

\ Canonical source package followed by the seed's one-time warmup input.
: compiler-input
    fresh constants$ source+ newline core$ source+ newline assembler+
    arithmetic$ source+ newline syscalls$ source+ newline image-builder$ source+ newline
    cli$ source+ newline s" build-finish" source+ newline input-size to build-source-size
    assembler+ syscalls$ source+ newline image-builder$ source+ newline cli$ source+ newline
    s" main" source+ newline input-size build-source-size - to warmup-size finish-input ;
\ The generated process receives Firth source as its arguments.
: command-char ( c -- ) pad c! pad 1 command+ ;
: rebuild-arguments ( output-z -- )
    s"  's" command+ 34 command-char bl command-char zcount command+
    34 command-char s"  rebuild'" command+ ;
