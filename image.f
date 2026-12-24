
\ Firth's native self-image builder. No host interpreter or external assembler
\ participates after the seed starts. The canonical source package is resident
\ at 'SOURCE. Live snapshots also retain later input without replaying it.
\ Return the live dictionary append cursor.
def dictionary-here ( -- a )
    0 [rbp] rax mov, rbp 8 #add, rax r14 mov,
    ret,

\ Reset stacks and enter evaluation of the rebuild source.
def compiler-enter
    rsp RS0 [r13] mov, rbp DS0 [r13] mov, rax rax xor,
    offset >scratch #call,
    offset eval #jmp,

\ Terminate a rebuild on an unknown source token.
def build-error
    rax rax test, offset6 error #jle,
    rdi 65 #mov, rax 60 #mov, syscall,

\ Report an image-build failure and exit.
: die ( a n -- ) 2 -rot sys_write, drop 70 sys_exit, ;

\ Require a valid image-build invariant.
: require ( flag -- ) 0= if s" invalid self-image" die then ;

\ Round a byte length up to the next page.
: align-page |PAGE| 1- + |PAGE| / |PAGE| * ;

\ Return the new image code base.
: build-base BUILD-CODE @d ;

\ Return the new image offset within the running compiler.
: build-offset build-base code-origin - ;

\ Return the new image code length.
: code-length BUILD-END @d build-base - ;

\ Return the new image dictionary length including its sentinel.
: dictionary-length dictionary-here BUILD-DICT @d - 24 + ;

\ Return the persistent source base.
: source-origin 'SOURCE @d ;

\ Preserve a data-relative registry of process-local ranges excluded from images.
: volatile ( address length -- )
    dup 0 >= require over 'DATA @d >= require
    2dup + 'DATA @d >DATA @d + <= require
    here >r VOLATILE-DATA @d , swap 'DATA @d - , ,
    r> 'DATA @d - VOLATILE-DATA !d ;

\ Return the retained source span being serialized, including live definitions on save.
: image-source-length SNAPSHOT @d if >SOURCE @d else #BUILD-SOURCE @d then ;

\ Return the permanent code cursor without executing an unfinished scratch fragment.
: permanent-end >SCRATCH @d dup 0= if drop code-origin 'c + then ;

\ Track the data-page offset being copied to the output buffer.
0 value data-page-offset

\ Track the registry node currently sanitizing a copied data page.
0 value data-reset-node

\ Track the beginning of a volatile range's overlap with the copied page.
0 value data-reset-start

\ Track the end of a volatile range's overlap with the copied page.
0 value data-reset-end

\ Header entries must refer to definitions emitted in this build.
: newest ( a n -- entry )
    FIND-LENGTH !d FIND-NAME !d
    >LAST @d
    begin dup BUILD-DICT @d >= while
        dup 8 + @ FIND-LENGTH @d = if
            dup 16 + @ source-origin + over 8 + @
            FIND-NAME @d FIND-LENGTH @d compare 0= if exit then
        then
        24 -
    repeat
    drop s" unresolved target definition" die ;

\ Return a new dictionary execution token relative to the new image.
: rebased-xt ( a n -- xt ) newest @ dup 0 < if build-offset + else build-offset - then ;

\ A separate zeroed page holds the output headers; live compiler state and
\ process pointers never enter the serialized data header.
: oh OUTPUT-HEADER @d ;

\ Clear registered process-local ranges in an output copy, preserving the running process.
: sanitize-data-page
    VOLATILE-DATA @d to data-reset-node
    begin data-reset-node while
        data-reset-node >dfa dup 8 + @ dup data-page-offset max to data-reset-start
        over 16 + @ + data-page-offset 4096 + min to data-reset-end
        data-reset-end data-reset-start > if
            oh 12288 + data-reset-start data-page-offset - +
            data-reset-end data-reset-start - erase
        then @ to data-reset-node
    repeat ;

\ Store a cell in the temporary ELF header.
: oh! ( n off -- ) oh + ! ;

\ Store a 32-bit field in the temporary ELF header.
: oh32! ( n off -- ) oh + l! ;

\ Store a 16-bit field in the temporary ELF header.
: oh16! ( n off -- ) oh + >r dup $ff and r@ c! 8 rshift r> 1+ c! ;

\ Store a field in the saved data header.
: data! ( n off -- ) oh 4096 + + ! ;

\ Return the image output descriptor.
: output ( -- fd ) OUTPUT-FD @d ;

\ Write all bytes to the image output descriptor.
: write-all ( a n -- )
    begin dup 0 > while
        2dup output -rot sys_write, dup 0 > require /string
    repeat 2drop ;

\ Write bytes followed by zero padding to the next page.
: write-padded ( a n -- )
    dup >r write-all r@ align-page r> - oh 8192 + swap write-all ;

\ Fill an ELF load segment and advance output offsets.
: segment ( flags va len memsz -- )
    OUTPUT-INDEX @d 56 * 64 + >r
    r@ 40 + oh! dup r@ 32 + oh!
    dup align-page OUTPUT-OFFSET @d + OUTPUT-OFFSET !d drop
    dup r@ 16 + oh! r@ 24 + oh!
    r@ 4 + oh32! 1 r@ oh32!
    |PAGE| r> 48 + oh!
    OUTPUT-INDEX @d 1+ OUTPUT-INDEX !d ;

\ Segment file offsets are assigned separately, before segment advances them.
: program-header ( flags va len memsz -- )
    OUTPUT-OFFSET @d OUTPUT-INDEX @d 56 * 72 + oh!
    segment ;

\ Return the preferred ELF code mapping address.
: code-va SNAPSHOT @d if code-origin else $401000 then ;

\ Calculate the preferred dictionary mapping address.
: dict-va code-va |CODE| |PAGE| * + ;

\ Calculate the preferred source mapping address.
: source-va dict-va |DICT| |PAGE| * + ;

\ Calculate the preferred data-header mapping address.
: header-va code-va |HDROFF| + ;

\ Calculate the data-stack mapping address.
: ds-va source-va |SOURCE| |PAGE| * + |PAGE| + ;

\ Calculate the return-stack mapping address.
: rs-va ds-va |STACK| |PAGE| * + |PAGE| + ;

\ Construct fresh ELF and runtime headers for the new image.
: prepare-headers
    0 16384 3 34 -1 0 sys_mmap, dup 0 > require OUTPUT-HEADER !d
    $464c457f 0 oh32! $10102 4 oh32!
    2 16 oh16! 62 18 oh16! 1 20 oh32!
    code-va s" start" rebased-xt + 24 oh!
    64 32 oh! 64 52 oh16! 56 54 oh16! #ELF-PHDRS 56 oh16!
    4096 OUTPUT-OFFSET !d 3 OUTPUT-INDEX !d
    7 code-va code-length |CODE| |PAGE| * program-header
    6 dict-va dictionary-length |DICT| |PAGE| * program-header
    6 source-va image-source-length |SOURCE| |PAGE| * program-header
    6 ds-va 0 |STACK| |PAGE| * program-header
    6 rs-va 0 |STACK| |PAGE| * program-header
    7 header-va >DATA @d |DATA| |PAGE| * program-header
    oh code-va header-va elf-dynamic
    |CODE| |PAGE| * #CODE data!
    code-va code-length + 'CODE data!
    |DATA| |PAGE| * #DATA data! header-va 'DATA data!
    >DATA @d >DATA data!
    |DICT| |PAGE| * #DICT data! dict-va dictionary-length + 'DICT data!
    dictionary-length >DICT data! dict-va dictionary-length + 24 - >LAST data!
    |SOURCE| |PAGE| * #SOURCE data! source-va 'SOURCE data!
    image-source-length >SOURCE data! #BUILD-SOURCE @d #BUILD-SOURCE data!
    VOLATILE-DATA @d VOLATILE-DATA data!
    |PAGE| #SCRATCH data! header-va |PAGE| + 'SCRATCH data!
    ds-va DS0 data! rs-va |STACK| |PAGE| * + RS0 data!
    s" main" rebased-xt 'MAIN data!
    s" accept" rebased-xt >ACCEPT data!
    s" lookup" rebased-xt >LOOKUP data!
    s" number," rebased-xt >NUMBER, data!
    s" compile," rebased-xt >COMPILE, data!
    s" execute," rebased-xt >EXECUTE data!
    s" build-error" rebased-xt >ERROR data! ;

\ Serialize dictionary entries with new-image execution tokens.
\ Keep the entry workspace separate from headers and the zero-padding page.
: write-dictionary
    oh 8192 + 24 write-all
    BUILD-DICT @d
    begin dup dictionary-here < while
        dup @ dup 0 < if build-offset + else build-offset - then oh 12288 + !
        dup 8 + @ oh 12296 + ! dup 16 + @ oh 12304 + !
        oh 12288 + 24 write-all 24 +
    repeat drop
    dictionary-length align-page dictionary-length - oh 8192 + swap write-all ;

\ Create the requested executable output file.
: open-output
    BUILD-OUTPUT @d 577 448 sys_open, dup 0 >= require OUTPUT-FD !d ;

\ Write the fresh runtime header, empty scratch, and sanitized allocated data pages.
: write-data
    oh 4096 + 4096 write-all oh 8192 + 4096 write-all
    8192 to data-page-offset
    begin data-page-offset >DATA @d < while
        oh 12288 + 4096 erase
        >DATA @d data-page-offset - 4096 min
        dup if 0 do
            data-page-offset i + >dfa c@ oh 12288 + i + c!
        loop else drop then
        sanitize-data-page oh 12288 + 4096 write-all
        data-page-offset 4096 + to data-page-offset
    repeat ;

\ Write the executable headers, code, dictionary, and sources.
: write-image
    prepare-headers open-output
    oh 4096 write-all build-base code-length write-padded
    write-dictionary source-origin image-source-length write-padded
    write-data
    output sys_close, 0= require ;

\ Exercise recursive calls for the native compiler self-check.
: self-recurse dup if 1- self-recurse else drop 42 then ;

\ Check arithmetic, recursion, and compiler behavior in the running image.
: self-check
    code-origin |HDROFF| + 'DATA @d = require
    $123456789abcdef0 56 rshift 18 = require
    s" self-image" s" self-image" compare 0= require
    3 self-recurse 42 = require
    0 7 0 do i + loop 2 * 42 = require ;

\ Discard transient dictionary entries before replacing the canonical trailer.
def restore-image-dictionary
    r14 IMAGE-DICT [r13] mov,
    rcx -24 [r14] lea, >LAST [r13] rcx mov,
    ret,

\ Install staged source only after CLI execution has transferred to rebuilding.
def install-build-source
    rsi STAGED-SOURCE [r13] mov, rsi rsi test, 1 #jnz, ret,
    rdi 'SOURCE [r13] mov, rcx STAGED-LENGTH [r13] mov,
    #BUILD-SOURCE [r13] rcx mov,
    cld, repe, movsb, ret,

\ Compile the embedded canonical sources into a new image.
: rebuild-code
    restore-image-dictionary install-build-source
    mark BUILD-CODE !d dictionary-here BUILD-DICT !d
    8192 >DATA !d 0 VOLATILE-DATA !d 0 SNAPSHOT !d nop,
    source-origin 'TIB !d #BUILD-SOURCE @d #TIB !d
    0 >IN !d 0 #IN !d 0 IN> !d
    ['] build-error >ERROR !d
    compiler-enter ;

\ Finish the compiled image, install its entry points, and serialize it.
: build-finish
    mark BUILD-END !d
    write-image 0 sys_exit, ;
