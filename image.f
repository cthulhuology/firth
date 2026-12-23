\ Firth's native self-image builder. No host interpreter or external assembler
\ participates after the seed starts. The canonical source package is resident
\ at 'SOURCE, followed by no transient input in generated images.

def dictionary-here ( -- a )
    0 [rbp] rax mov, rbp 8 #add, rax r14 mov,
    ret,

def compiler-enter
    rsp RS0 [r13] mov, rbp DS0 [r13] mov, rax rax xor,
    offset >scratch #call,
    offset eval #jmp,

def build-error
    rax rax test, offset6 error #jle,
    rdi 65 #mov, rax 60 #mov, syscall,

: die ( a n -- ) 2 -rot sys_write, drop 70 sys_exit, ;
: require ( flag -- ) 0= if s" invalid self-image" die then ;
: align-page |PAGE| 1- + |PAGE| / |PAGE| * ;
: build-base BUILD-CODE @d ;
: build-offset build-base code-origin - ;
: code-length BUILD-END @d build-base - ;
: dictionary-length dictionary-here BUILD-DICT @d - 24 + ;
: source-origin 'SOURCE @d ;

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
: rebased-xt ( a n -- xt ) newest @ dup 0 < if build-offset + else build-offset - then ;

\ A separate zeroed page holds the output headers; live compiler state and
\ process pointers never enter the serialized data header.
: oh OUTPUT-HEADER @d ;
: oh! ( n off -- ) oh + ! ;
: oh32! ( n off -- ) oh + l! ;
: oh16! ( n off -- ) oh + >r dup $ff and r@ c! 8 rshift r> 1+ c! ;
: data! ( n off -- ) oh 4096 + + ! ;
: output ( -- fd ) OUTPUT-FD @d ;
: write-all ( a n -- )
    begin dup 0 > while
        2dup output -rot sys_write, dup 0 > require /string
    repeat 2drop ;
: write-padded ( a n -- )
    dup >r write-all r@ align-page r> - oh 8192 + swap write-all ;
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
: code-va $401000 ;
: dict-va code-va |CODE| |PAGE| * + ;
: source-va dict-va |DICT| |PAGE| * + ;
: header-va code-va |HDROFF| + ;
: ds-va source-va |SOURCE| |PAGE| * + |PAGE| + ;
: rs-va ds-va |STACK| |PAGE| * + |PAGE| + ;
: prepare-headers
    0 12288 3 34 -1 0 sys_mmap, dup 0 > require OUTPUT-HEADER !d
    $464c457f 0 oh32! $10102 4 oh32!
    2 16 oh16! 62 18 oh16! 1 20 oh32!
    code-va s" start" rebased-xt + 24 oh!
    64 32 oh! 64 52 oh16! 56 54 oh16! 6 56 oh16!
    4096 OUTPUT-OFFSET !d 0 OUTPUT-INDEX !d
    7 code-va code-length |CODE| |PAGE| * program-header
    6 dict-va dictionary-length |DICT| |PAGE| * program-header
    6 source-va #BUILD-SOURCE @d |SOURCE| |PAGE| * program-header
    6 ds-va 0 |STACK| |PAGE| * program-header
    6 rs-va 0 |STACK| |PAGE| * program-header
    7 header-va 4096 |DATA| |PAGE| * program-header
    |CODE| |PAGE| * #CODE data!
    code-va code-length + 'CODE data!
    |DATA| |PAGE| * #DATA data! header-va 'DATA data!
    >DATA @d >DATA data!
    |DICT| |PAGE| * #DICT data! dict-va dictionary-length + 'DICT data!
    dictionary-length >DICT data! dict-va dictionary-length + 24 - >LAST data!
    |SOURCE| |PAGE| * #SOURCE data! source-va 'SOURCE data!
    #BUILD-SOURCE @d dup >SOURCE data! #BUILD-SOURCE data!
    |PAGE| #SCRATCH data! header-va |PAGE| + 'SCRATCH data!
    ds-va DS0 data! rs-va |STACK| |PAGE| * + RS0 data!
    s" main" rebased-xt 'MAIN data!
    s" accept" rebased-xt >ACCEPT data!
    s" lookup" rebased-xt >LOOKUP data!
    s" number," rebased-xt >NUMBER, data!
    s" compile," rebased-xt >COMPILE, data!
    s" execute," rebased-xt >EXECUTE data!
    s" build-error" rebased-xt >ERROR data! ;
: write-dictionary
    oh 8192 + 24 write-all
    BUILD-DICT @d
    begin dup dictionary-here < while
        dup @ dup 0 < if build-offset + else build-offset - then oh 512 + !
        dup 8 + @ oh 520 + ! dup 16 + @ oh 528 + !
        oh 512 + 24 write-all 24 +
    repeat drop
    dictionary-length align-page dictionary-length - oh 8192 + swap write-all ;
: open-output
    BUILD-OUTPUT @d 577 448 sys_open, dup 0 >= require OUTPUT-FD !d ;
: write-image
    prepare-headers open-output
    oh 4096 write-all build-base code-length write-padded
    write-dictionary source-origin #BUILD-SOURCE @d write-padded
    oh 4096 + 4096 write-all
    output sys_close, 0= require ;
: self-recurse dup if 1- self-recurse else drop 42 then ;
: self-check
    code-origin |HDROFF| + 'DATA @d = require
    $123456789abcdef0 56 rshift 18 = require
    s" self-image" s" self-image" compare 0= require
    3 self-recurse 42 = require
    0 7 0 do i + loop 2 * 42 = require ;
: rebuild-code
    mark BUILD-CODE !d dictionary-here BUILD-DICT !d
    8192 >DATA !d nop,
    source-origin 'TIB !d #BUILD-SOURCE @d #TIB !d
    0 >IN !d 0 #IN !d 0 IN> !d
    ['] build-error >ERROR !d
    compiler-enter ;
: build-finish
    mark BUILD-END !d
    write-image 0 sys_exit, ;
