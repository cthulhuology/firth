\ SwiftForth words used by the RDNA backend and the haiku compiler.
\ Scratch compilation stays in force: no blank lines inside a colon body.
\ Haiku language words live in a side wordlist so they do not replace Firth.

\ Store a cell without reading below the stored pair.
def !x ( n a -- )
    rcx rax mov,
    rax -8 [rbp] mov,
    rbp -8 #add,
    0 [rcx] rax mov,
    rax -8 [rbp] mov,
    rbp -8 #add,
    ret,

\ Zero n bytes. A non-positive count clears nothing.
: erase ( a n -- )
    dup 0> 0= if 2drop exit then
    0 do dup i + 0 swap c! loop drop ;

\ True when the unsigned cell below is smaller.
: u< ( u1 u2 -- flag )
    2dup xor 0< if nip 0< else < then ;

\ True when the unsigned cell below is larger.
: u> ( u1 u2 -- flag )
    swap u< ;

\ Do nothing.
: noop ( -- ) ;

\ Advance the data frontier to the next cell boundary.
: align ( -- )
    here 7 + -8 and here - allot ;

\ Write bytes to a file descriptor. The count is the Linux result.
: write ( fd a n -- n )
    sys_write, ;

\ Store a cell pair. x2 lands at a and x1 at the next cell.
: 2! ( x1 x2 a -- )
    swap over !x cell+ !x ;

\ Fetch a cell pair stored by 2!.
: 2@ ( a -- x1 x2 )
    dup cell+ @ swap @ ;

\ Name a cell pair in the data segment.
: 2variable ( "name" -- )
    ['] create call-xt
    0 , 0 , ; immediate

\ Copy text and append a NUL.
: zplace ( a n dest -- )
    2dup + >r swap move 0 r> c! ;

\ Open for reading.
: r/o ( -- fam ) 0 ;

\ Open for writing.
: w/o ( -- fam ) 1 ;

\ Open for reading and writing.
: r/w ( -- fam ) 2 ;

\ Open a counted path. A zero ior is success.
: open-file ( a n fam -- fd ior )
    >r >path r> 0 sys_open,
    dup 0< if drop 0 -1 else 0 then ;

\ Close a descriptor opened by open-file.
create stat-buf 144 allot

\ Return the file length as a double and an ior.
: file-size ( fd -- lo hi ior )
    stat-buf sys_fstat,
    dup 0< if drop 0 0 -1 else drop stat-buf 48 + @ 0 0 then ;

\ Read into a buffer. u2 is the byte count actually read.
: read-file ( a u fd -- u2 ior )
    -rot sys_read,
    dup 0< if drop 0 -1 else 0 then ;

\ Close a descriptor. A zero ior is success.
: close-file ( fd -- ior )
    sys_close, 0< if -1 else 0 then ;

\ Catch frames remember the data stack and the return address of catch.
>DATA @d constant catch-sp-off

0 ,

\ Saved return-stack pointers for nested catch frames.
>DATA @d constant catch-rsp-off

32 cells allot

\ Saved data-stack pointers for nested catch frames.
>DATA @d constant catch-rbp-off

32 cells allot

\ Saved x87 registers and environment for each nested exception frame.
>DATA @d constant catch-fp-off

32 128 * allot

\ Run xt. Return 0, or the nonzero code passed to throw.
\ Data, return, and floating stacks are restored when throw unwinds.
def catch ( xt -- 0|code )
    r8 rax mov,
    rcx catch-sp-off #mov,
    rdx r13 mov,
    rdx rcx add,
    r9 0 [rdx] mov,
    rcx catch-rsp-off #mov,
    r11 r13 mov,
    r11 rcx add,
    r10 r9 mov,
    r10 3 #shl,
    r11 r10 add,
    0 [r11] rsp mov,
    rcx catch-rbp-off #mov,
    r11 r13 mov,
    r11 rcx add,
    r11 r10 add,
    0 [r11] rbp mov,
    r10 4 #shl, rcx catch-fp-off #mov,
    r11 r13 mov, r11 rcx add, r11 r10 add,
    0 [r11] fnsave, 0 [r11] frstor,
    r9 1 #add,
    0 [rdx] r9 mov,
    r8 r8 test,
    3 #jns,
    r8 neg,
    r8 rbx add,
    rax -8 [rbp] mov,
    rbp -8 #add,
    r8 call,
    rcx catch-sp-off #mov,
    rdx r13 mov,
    rdx rcx add,
    r9 0 [rdx] mov,
    r9 1 #sub,
    0 [rdx] r9 mov,
    0 [rbp] rax mov,
    rbp 8 #add,
    rax rax xor,
    ret,

\ Text of the latest abort" or ?err message.
create errmsg 256 allot

\ Length of the text in errmsg, excluding the NUL.
0 value errmsg-n

\ Remember a diagnostic. Longer text is truncated to 255 bytes.
: errmsg! ( a n -- )
    dup 255 > if drop 255 then
    dup to errmsg-n
    errmsg swap move
    0 errmsg errmsg-n + c! ;

\ Address and length of the latest diagnostic.
: @errmsg ( -- a n )
    errmsg errmsg-n ;

\ Report an exception when no catch frame exists instead of restoring invalid stacks.
: uncaught-throw ( code -- )
    dup -2 = if drop @errmsg else drop s" uncaught Forth exception" then
    2 -rot sys_write, drop
    10 pad c! 2 pad 1 sys_write, drop
    1 sys_exit, ;

\ Unwind to the newest catch when n is nonzero. Zero is discarded.
def throw ( n -- )
    rax rax test,
    5 #jz, patch
    rax -8 [rbp] mov,
    rbp -8 #add,
    ret,
    resolve
    rcx catch-sp-off #mov,
    rdx r13 mov,
    rdx rcx add,
    r9 0 [rdx] mov,
    r9 r9 test,
    5 #jz, patch
    offset uncaught-throw #jmp,
    resolve
    r9 1 #sub,
    0 [rdx] r9 mov,
    r10 r9 mov,
    r10 3 #shl,
    rcx catch-rbp-off #mov,
    r11 r13 mov,
    r11 rcx add,
    r11 r10 add,
    rbp 0 [r11] mov,
    rcx catch-rsp-off #mov,
    r11 r13 mov,
    r11 rcx add,
    r11 r10 add,
    rsp 0 [r11] mov,
    r10 4 #shl, rcx catch-fp-off #mov,
    r11 r13 mov, r11 rcx add, r11 r10 add,
    0 [r11] frstor,
    ret,

\ Throw -2 with a message when the flag is true.
: ?err ( flag a n -- )
    rot if errmsg! -2 throw else 2drop then ;

\ Branch reference saved while abort" compiles its message.
variable abort-ref

\ Throw -2 with the following message when the flag is true.
: abort" ( flag "msg" -- )
    ['] if call-xt
    abort-ref !x
    ['] s" call-xt
    ['] errmsg! compile, drop
    -2 lit,
    ['] throw compile, drop
    abort-ref @
    ['] then call-xt
    0 abort-ref !x ; immediate

\ libc heap and clock, then the library selection returns to raylib.
library libc libc.dll libc.so.6

\ Allocate raw bytes. A null result is failure.
function: malloc ( n -- a )

\ Release one malloc block. The Forth name is captured before ANS free.
function: free ( a -- )

\ Read a monotonic clock into a timespec.
function: clock_gettime ( n a -- n )

\ Wall-clock timeval. The second argument is a timezone pointer.
function: gettimeofday ( a a -- n )

\ Break a timeval into local calendar fields.
function: localtime ( a -- a )

\ Allocate u bytes. A zero ior returns the address.
: allocate ( u -- a ior )
    malloc dup 0= if -1 else 0 then ;

\ Call the libc free captured before the ANS name below.
: (free) ( a -- )
    free ;

\ Release an address from allocate. The ior is zero.
\ A planted zero keeps the void return from reading past an empty stack.
: free ( a -- ior )
    0 swap (free) ;

\ Monotonic milliseconds, used as a host deadline.
create timespec 16 allot

\ Milliseconds since an arbitrary monotonic origin.
: counter ( -- ms )
    1 timespec clock_gettime drop
    timespec @ 1000 * timespec 8 + @ 1000000 / + ;

\ Call xt and return to the caller. Core execute tail-jumps.
: execute ( xt -- )
    call-xt ;

\ Side wordlists. Zero is the Firth dictionary.
0 value current-wid

\ Highest id handed out by wordlist.
0 value wid-seq

\ Entries recorded while a side wordlist was current.
create w-ent 256 cells allot

\ Name lengths. The dictionary length is cleared so Firth lookup skips them.
create w-len 256 cells allot

\ Wordlist id of each side entry.
create w-wid 256 cells allot

\ How many side entries are recorded.
0 value w-n

\ Create an empty wordlist id.
: wordlist ( -- wid )
    wid-seq 1+ dup to wid-seq ;

\ Return the wordlist that receives new definitions.
: get-current ( -- wid )
    current-wid ;

\ Select the wordlist that receives new definitions.
: set-current ( wid -- )
    to current-wid ;

\ Execution token relative to the image being written.
\ Outside a rebuild the token is already relative to this image.
: rebase-xt ( xt -- xt' )
    BUILD-CODE @d 0= if exit then
    dup 0< if build-offset + else build-offset - then ;

\ Dictionary entry address in the image being written.
\ The saved dictionary begins with a 24-byte sentinel, ahead of the
\ first entry compiled during the rebuild.
: image-entry ( entry -- entry' )
    BUILD-DICT @d dup 0= if drop exit then
    - 24 + dict-va + ;

\ Remember the newest dictionary entry in the current side wordlist.
\ A zero length hides it from Firth lookup without moving the name.
: note-wid ( -- )
    current-wid 0= if exit then
    w-n 256 >= if s" haiku wordlist is full" cli-fail then
    >LAST @d
    dup image-entry w-ent w-n cells + !x
    dup 8 + @ w-len w-n cells + !x
    8 + 0 swap !x
    current-wid w-wid w-n cells + !x
    w-n 1+ to w-n ;

\ Wordlist id under test. A loop index also lives on the return stack.
0 value search-wid

\ Search one side wordlist. A hit leaves the xt and a nonzero flag.
: search-wordlist ( a n wid -- 0 | xt 1 )
    to search-wid
    w-n 0 ?do
        w-wid i cells + @ search-wid = if
            w-len i cells + @ over = if
                2dup
                w-ent i cells + @ 16 + @ source-origin +
                w-len i cells + @
                compare 0= if
                    2drop
                    w-ent i cells + @ @ 1
                    unloop exit
                then
            then
        then
    loop
    2drop 0 ;

\ Execution token of Firth's colon, captured before the wrapper below.
: forth-colon ( -- xt )
    ['] : ;

\ Define a word. Side-wordlist names stay out of Firth lookup.
: :
    forth-colon call-xt
    note-wid ; immediate

\ Kinds of locals in the definition being compiled. 1 means uninitialized.
create local-kind 16 cells allot

\ True after the bar in a local list.
0 value local-bar

\ Compile SwiftForth locals. The rightmost initialized name receives the top cell.
\ Names after the bar are set to zero and do not pop the data stack.
: {: ( "name ... | name ... :}" -- )
    $e9 ,c
    'c 'code + to local-hole
    0 ,c 0 ,c 0 ,c 0 ,c
    0 to local-n
    0 to local-bar
    begin
        token dup 0= if s" unclosed locals" cli-fail then
        2dup s" :}" compare 0= if
            2drop -1
        else
            2dup s" |" compare 0= if
                2drop 1 to local-bar 0
            else
                local-n 16 < 0= if s" too many locals" cli-fail then
                (make-local)
                >LAST @d local-ents local-n cells + !
                local-bar local-kind local-n cells + !
                local-n 1+ to local-n
                0
            then
        then
    until
    'c 'code + local-hole 4 + - local-hole l!
    local-n
    begin
        dup 0>
    while
        1-
        dup local-kind swap cells + @ if 0 lit, then
        dup local-ents swap cells + @ @
        compile-setter
    repeat
    drop
    0 to local-hole ; immediate

\ Start a SwiftForth package. The name is consumed and definitions stay visible.
: package ( "name" -- )
    token 2drop ; immediate

\ Following definitions stay in the same dictionary.
: public ( -- ) ; immediate

\ Following definitions stay in the same dictionary.
: private ( -- ) ; immediate

\ End a package marker. Visibility does not change.
: end-package ( -- ) ; immediate

\ Shared registry capacity for GPU, model, transport, and filesystem policies.
128 constant defer-capacity

\ Defer slots, as data offsets so a moved image still finds them.
create defer-xts defer-capacity cells allot

\ Data offsets of the cells those words call through.
create defer-offs defer-capacity cells allot

\ How many defer words exist.
0 value defer-n

\ Call the xt stored at a data offset. A zero xt is a no-op.
: (defer) ( off -- )
    @d dup if call-xt else drop then ;

\ Store an xt into a defer slot.
: store-off ( xt off -- )
    swap rebase-xt swap !d ;

\ Find the data offset of a defer word. Zero means it is not a defer.
: find-off ( xt -- off )
    rebase-xt
    defer-n 0 ?do
        dup defer-xts i cells + @ = if
            drop defer-offs i cells + @ unloop exit
        then
    loop
    drop 0 ;

\ Remember a defer word and the offset its body loads.
: remember-defer ( xt off -- )
    defer-n defer-capacity >= if 2drop s" defer table is full" cli-fail then
    defer-offs defer-n cells + !x
    rebase-xt defer-xts defer-n cells + !x
    defer-n 1+ to defer-n ;

\ Execution token of the defer runner.
: defer-runner ( -- xt )
    ['] (defer) ;

\ Name a word that calls whatever xt was stored with is.
: defer ( "name" -- )
    scratch>
    >DATA @d >r
    0 ,
    entry,
    r@ lit,
    defer-runner compile, drop
    $c3 ,c
    >LAST @d @ r> remember-defer
    >scratch ; immediate

\ Compile a store of the top xt into a defer word.
: is ( "name" -- )
    token name>xt
    dup 0= if s" is: unknown word" cli-fail then
    find-off
    dup 0= if s" is: not a defer" cli-fail then
    lit,
    ['] store-off compile, drop ; immediate

\ Saved parameter pointer for the C callback currently running.
>DATA @d constant cb-frame-off

variable cb-frame

\ Private data stack for a C callback. The adapter is not reentrant.
>DATA @d constant cb-stack-off

create cb-stack 4096 allot

\ Enter a Forth word from a C call.
\ The stub left the org-relative xt in r11. Callee-saved registers are restored.
def runcb
    rbx push,
    rbp push,
    r12 push,
    r13 push,
    r14 push,
    r15 push,
    r9 push,
    r8 push,
    rcx push,
    rdx push,
    rsi push,
    rdi push,
    org,
    r13 rbx mov,
    r13 |HDROFF| #add,
    rcx r13 mov,
    rcx cb-frame-off #add,
    0 [rcx] rsp mov,
    rbp r13 mov,
    rbp cb-stack-off #add,
    rax rax xor,
    r11 rbx add,
    r11 call,
    rcx r13 mov,
    rcx cb-frame-off #add,
    rsp 0 [rcx] mov,
    rdi pop,
    rsi pop,
    rdx pop,
    rcx pop,
    r8 pop,
    r9 pop,
    r15 pop,
    r14 pop,
    r13 pop,
    r12 pop,
    rbp pop,
    rbx pop,
    ret,

\ First C argument of the active callback.
: _param_0 ( -- x ) cb-frame @ @ ;

\ Second C argument of the active callback.
: _param_1 ( -- x ) cb-frame @ cell+ @ ;

\ Third C argument of the active callback.
: _param_2 ( -- x ) cb-frame @ 2 cells + @ ;

\ Fourth C argument of the active callback.
: _param_3 ( -- x ) cb-frame @ 3 cells + @ ;

\ Fifth C argument of the active callback.
: _param_4 ( -- x ) cb-frame @ 4 cells + @ ;

\ Sixth C argument of the active callback.
: _param_5 ( -- x ) cb-frame @ 5 cells + @ ;

\ Add a code offset to the running image base.
: add-off ( base off -- addr )
    + ;

\ Emit the mov-immediate and jump that C will call.
\ The result is the raw code cursor. callback: rebases it.
: plant-stub ( xt -- off )
    'c >r
    $49 ,c $bb ,c
    rebase-xt
    8 0 do dup $ff and ,c 8 rshift loop drop
    $e9 ,c
    ['] runcb r@ 15 + -
    dup $ff and ,c 8 rshift
    dup $ff and ,c 8 rshift
    dup $ff and ,c 8 rshift
    $ff and ,c
    r> ;

\ Build a C entry that calls a Forth word and name the word that pushes it.
\ Usage: callback: forth-word c-name
: callback: ( "forth-word" "c-name" -- )
    token name>xt
    dup 0= if s" missing callback word" cli-fail then
    >r scratch>
    r> plant-stub >r
    entry,
    ['] code-origin compile, drop
    r> rebase-xt lit,
    ['] add-off compile, drop
    $c3 ,c
    >scratch ; immediate

\ Size of one address cell.
: cell ( -- n )
    8 ;

\ Compile text through the next quote, then type it.
: ." ( "ccc<quote>" -- )
    ['] s" call-xt
    ['] type compile, drop ; immediate

\ Exception frames contain live stack addresses and x87 register state.
catch-sp-off >dfa cell volatile
catch-rsp-off >dfa 32 cells volatile
catch-rbp-off >dfa 32 cells volatile
catch-fp-off >dfa 32 128 * volatile

