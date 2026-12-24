
\ core.f
\ include constants
\ Initialize Firth from libc's main(argc, argv), then call the selected word.
def start-firth
    org,			\ rbx = code-segment base, even when start is not first
    r13 rbx mov,
    r13 |HDROFF| #add,	\ r13 = header = code base + |HDROFF| (position-independent)
    ARGC [r13] rdi mov, ARGV [r13] rsi mov,
    rcx ELF-IMPORTS 8 + [r13] lea, LIBDL [r13] rcx mov,
    rax rdi mov,
    rsp RS0 [r13] mov,
    rbp DS0 [r13] mov,
    r12 'CODE [r13] mov,
    r14 'DICT [r13] mov,
    IMAGE-DICT [r13] r14 mov,
    r15 'SOURCE [r13] mov,
    rdx 'MAIN [r13] mov,
    rdx rbx add,
    rdx call,
    'c 1 + 0 #jmp,         \ main returning continues at quit (patched below)

\ Return the running image code base.
def code-origin ( -- a )
    0 [rbp] rax mov, rbp 8 #add, rax rbx mov,
    ret,

\ While rebuilding, emission belongs to the new image. Otherwise its origin
\ is the current image's runtime base. Used only to calculate org,'s offset.
def assembly-origin ( -- a )
    0 [rbp] rax mov, rbp 8 #add, rax BUILD-CODE [r13] mov,
    rax rax test, 3 #jnz, rax rbx mov,
    ret,

\ save the code cursor and point r12 at the scratch page
def >scratch ( -- )
    rcx >SCRATCH [r13] mov, rcx rcx test,
    1 #jz, ret,
    >SCRATCH [r13] r12 mov,	\ save the code cursor
    r12 'SCRATCH [r13] mov,	\ r12 = scratch base
    ret,

\ plant ret at the fragment end, restore the code cursor, run the fragment
def scratch> ( -- )
    rcx >SCRATCH [r13] mov, rcx rcx test,
    1 #jnz, ret,
    rcx $C3 #mov,
    0 [r12] rcx movb,		\ ret, at the end of the fragment
    r12 >SCRATCH [r13] mov,	\ r12 = saved code cursor
    rdx 'SCRATCH [r13] mov,	\ rdx = scratch base to call
    rcx rcx xor,
    >SCRATCH [r13] rcx mov,	\ clear the saved cursor
    rdx call,			\ run the fragment; emitters advance r12
    ret,
\ Resolve the startup continuation after the scratch helpers. The reference
\ lives on the assembler data stack, so it survives scratch fragment returns.
'c over 4 + - swap code-origin + imm32!

\ reset stack pointers, accept words eval loop
def quit ( -- )
    \ reset stacks
    rsp RS0 [r13] mov,
    rbp DS0 [r13] mov,
    offset >scratch #call,

    \ Read the next input buffer while preserving the fragment result.
    def refill
        \ The reader returns a length in tos; preserve the fragment result.
        0 [rbp] rax mov, rbp 8 #add,
        \ read input
        rdx >ACCEPT [r13] mov,	\ load 'ACCEPT xt
        rdx rbx add,		\ compute absolute addr
        rdx call,               \ call 'ACCEPT
        rax 0 #cmp,
        offset6 quit #je,       \ nothing to read: reset and wait
        \ todo: at end of source, revector >ACCEPT to an accept that waits on a
        \ todo: UI input buffer, instead of quit re-reading the same source
        rax -8 [rbp] mov, rbp -8 #add,

    \ lookup words and eval loop
    def eval
        rdx >LOOKUP [r13] mov,	\ load 'LOOKUP xt
        rdx rbx add,            \ fixup address
        rdx call,               \
        rdx >EXECUTE [r13] mov, \ EXECUTE xt < 0
	rdx rbx add,
	rdx call,
        rdx >COMPILE, [r13] mov, \ COMPILE xt > 0
        rdx rbx add,
        rdx call,
        rdx >NUMBER, [r13] mov, \ LITERAL xt == 0
        rdx rbx add,            \ return 0  if quit
        rdx call,		\ return -1 if compiled
        rdx >ERROR [r13] mov,	\ if tos >0, throw error!
        rdx rbx add,
        rdx call,               \ error should exit / quit
    \ check if end of the input buffer
    rcx >IN [r13] mov,	\ load >IN
    rdx #TIB [r13] mov,	\ load #TIB
    rcx rdx cmp,
    offset6 eval #jl,	\ eval next word if >IN < #TIB
    \ A scratch boundary runs its fragment and selects fresh scratch. A
    \ permanent-code boundary keeps emitting in place across the next refill.
    rcx >SCRATCH [r13] mov, rcx rcx test, 10 #jz,
    offset scratch> #call,
    offset >scratch #call,
    rcx 320 [r13] mov, rcx rcx test, 7 #jz,
    248 [r13] rcx mov,
    rcx 328 [r13] mov, rcx rcx test, 7 #jz,
    256 [r13] rcx mov,
    rcx 336 [r13] mov, rcx rcx test, 7 #jz,
    264 [r13] rcx mov,
    rcx 344 [r13] mov, rcx rcx test, 7 #jz,
    272 [r13] rcx mov,
    rcx 352 [r13] mov, rcx rcx test, 7 #jz,
    280 [r13] rcx mov,
    rcx 360 [r13] mov, rcx rcx test, 7 #jz,
    288 [r13] rcx mov,
    rcx rcx xor,
    320 [r13] rcx mov,
    328 [r13] rcx mov,
    336 [r13] rcx mov,
    344 [r13] rcx mov,
    352 [r13] rcx mov,
    360 [r13] rcx mov,
    offset refill #jmp,

\ Enter through libc so TLS, constructors, and dynamic loading are initialized.
\ A zero import slot permits the standalone static bootstrap smoke to enter.
def start
    org, r13 rbx mov, r13 |HDROFF| #add,
    rdi 0 [rsp] mov, rsi 8 [rsp] lea,
    r11 ELF-IMPORTS [r13] mov, r11 r11 test,
    offset6 start-firth #jz,
    r9 rdx mov, rdx rsi mov, rsi rdi mov,
    rdi offset7 start-firth #lea,
    rsp -16 #and, rax push, rsp push,
    rcx rcx xor, r8 r8 xor, rbp rbp xor,
    r11 call,
    rdi 127 #mov, rax 60 #mov, syscall,

\ publish the code cursor (r12 - rbx, an org-relative xt) into header field n,
\ then drop n. Used as >ACCEPT :HEADER before def accept. Hooks stay pending
\ until the input boundary, so dispatch never enters an unfinished body. An
\ ordinary emitter runs in the enclosing scratch fragment with its operand.
def :HEADER ( n -- )
    rdx r12 mov,
    rdx rbx sub,		\ rdx = r12 - rbx  (the next word's xt)
    rcx r13 mov,
    rcx rax add,
    rcx 72 #add,            \ stage hooks until the input buffer completes
    0 [rcx] rdx mov,		\ pending hook = org-relative cursor
    rax -8 [rbp] mov,		\ drop n
    rbp -8 #add,
    ret,
\ the vectored reader. no syscall: input is already resident. this variant
\ points 'TIB at the source segment; other variants point it at a UI input
\ buffer or at freshly loaded source. resets the per-word cursors, returns len
>ACCEPT :HEADER

\ Read the preloaded source buffer through the reader hook.
def accept ( -- n )
    rdx rdx xor,		\ clear #IN >IN IN> 'LINE
    #IN [r13] rdx mov,
    >IN [r13] rdx mov,
    IN> [r13] rdx mov,
    'LINE [r13] rdx mov,	\ 'LINE = 0 (start of the first line)
    rcx 'SOURCE [r13] mov,	\ 'TIB = 'SOURCE
    'TIB [r13] rcx mov,
    rax >SOURCE [r13] mov,	\ #TIB = >SOURCE (bytes written so far)
    #TIB [r13] rax mov,
    rdx 1 #mov,
    #LINE [r13] rdx mov,	\ #LINE = 1
    ret,

\ Select scratch when a newline terminates an empty or whitespace-only line.
\ RCX is the newline's input offset; the parser saves it around this call.
\ Leave the cached data-stack TOS untouched.
def blank-line
    r8 rcx mov,
    'c
    r8 r8 test, offset6 >scratch #jz,
    r8 dec,
    r9 'TIB [r13] mov, r9 r8 add,
    r10 r10 xor, r10 0 [r9] movb,
    r10 10 #cmp, offset6 >scratch #je,
    r10 32 #cmp, 1 #jle, ret,
    'c 5 + - #jmp,

\ parse the next word in 'TIB from >IN: skip leading whitespace (byte <= 32),
\ set IN> at the word start, scan to the next whitespace, set #IN. >IN is left
\ just past the word. leaves the data stack alone; bounded by #TIB.
\ A blank physical line selects scratch while ordinary newlines keep context.
def parse ( "name" -- )
    \ --- skip leading whitespace ---
    'c					\ compile-time: loop top L1 on the data stack
    rcx >IN [r13] mov,
    rdx #TIB [r13] mov,
    rcx rdx cmp,
    5 #jl, patch			\ >IN < #TIB: continue, else break (input exhausted)
    r11 'TIB [r13] mov,
    r11 rcx add,
    r10 r10 xor,
    r10 0 [r11] movb,			\ r10 = byte at 'TIB + >IN
    r10 32 #cmp,
    5 #jle, patch			\ byte <= 32: continue, else break (word start found)
    \ whitespace: track newlines for error reporting
    r10 10 #cmp,
    5 #je, patch			\ char == 10: run the newline block; else skip it
    rcx push, offset blank-line #call, rcx pop,
    rdx #LINE [r13] mov,
    rdx 1 #add,
    #LINE [r13] rdx mov,		\ #LINE++
    rdx rcx mov,
    rdx 1 #add,
    'LINE [r13] rdx mov,		\ 'LINE = >IN + 1  (start of the next line)
    resolve				\ newline-skip lands here
    rcx 1 #add,
    >IN [r13] rcx mov,			\ >IN++
    rot 'c 5 + - #jmp,			\ loop back to L1
    resolve				\ word-start break lands here
    resolve				\ input-exhausted break lands here
    \ --- IN> = >IN (word start) ---
    rcx >IN [r13] mov,
    IN> [r13] rcx mov,
    \ --- scan the word ---
    'c					\ loop top L2
    rcx >IN [r13] mov,
    rdx #TIB [r13] mov,
    rcx rdx cmp,
    5 #jl, patch			\ in bounds: continue, else break (end of input)
    r11 'TIB [r13] mov,
    r11 rcx add,
    r10 r10 xor,
    r10 0 [r11] movb,
    r10 32 #cmp,
    5 #jg, patch			\ byte > 32: continue, else break (word end)
    rcx 1 #add,
    >IN [r13] rcx mov,			\ >IN++
    rot 'c 5 + - #jmp,			\ loop back to L2
    resolve				\ word-end break lands here
    resolve				\ end-of-input break lands here
    \ --- #IN = >IN - IN> ---
    rcx >IN [r13] mov,
    rdx IN> [r13] mov,
    rcx rdx sub,			\ rcx = >IN - IN>  (word length)
    #IN [r13] rcx mov,
    ret,
\ parse the next word, then search the dictionary for it. push the old tos and
\ leave the word's xt (sign = immediate flag) or 0 if not found. entry 0 is the
\ 0 0 0 sentinel at 'DICT, so a zero xt means we've run off the end.
>LOOKUP :HEADER

\ Find the newest dictionary entry matching the next token.
def lookup ( -- xt )
    offset parse #call,			\ parse the next word -> IN> #IN
    0 [rbp] rax mov,			\ push old tos
    rbp 8 #add,
    rax rax xor,			\ default result: xt = 0 (not found)
    rdx >LAST [r13] mov,		\ rdx = newest entry
    cld,				\ string compares run forward
    'c					\ SL: search-loop top (compile-time data stack)
    rcx 0 [rdx] mov,			\ entry xt
    rcx rcx test,
    5 #jnz, patch			\ xt != 0: examine; else entry 0 -> not found (refs: nf)
    rcx 8 [rdx] mov,			\ entry length
    r10 #IN [r13] mov,
    rcx r10 cmp,
    5 #je, patch			\ len == #IN: compare bytes; else skip compare (refs: nf lm)
    rsi 'TIB [r13] mov,
    r8 IN> [r13] mov,
    rsi r8 add,				\ rsi = 'TIB + IN>        (the token)
    rdi 'SOURCE [r13] mov,
    r8 16 [rdx] mov,
    rdi r8 add,				\ rdi = 'SOURCE + off     (the entry name)
    rcx #IN [r13] mov,			\ rcx = byte count
    repe, cmpsb,			\ ZF = 1 iff all #IN bytes equal
    resolve				\ length-mismatch lands here (ZF = 0)
    9 #jnz,				\ no match: skip the 9-byte found block
    rax 0 [rdx] mov,			\ match: xt = entry xt  (4 bytes)
    patch				\ match: jump to the end (5 bytes) (refs: nf fd)
    rdx 24 #sub,			\ next entry (down toward 'DICT)
    rot 'c 5 + - #jmp,			\ loop back to SL
    resolve				\ fd: match -> end
    resolve				\ nf: not found -> end
    ret,
\ execute, : the eval dispatch hook. run the word only if it is immediate
\ (xt < 0), leaving -1; otherwise leave the xt for compile,.
>EXECUTE :HEADER

\ Dispatch an immediate execution token during compilation.
def execute, ( xt -- )
    rax rax test,
    1 #js,			\ xt < 0: skip the ret, fall into the body
    ret,			\ xt >= 0: leave for compile,
    r10 rax mov,
    r10 neg,			\ r10 = -xt = code offset
    rax -8 [rbp] mov,		\ drop xt, rax = caller tos
    rbp -8 #add,
    rdx r10 mov,
    rdx rbx add,		\ absolute addr
    rdx call,			\ run it
    0 [rbp] rax mov,		\ push its result
    rbp 8 #add,
    rax -1 #mov,		\ leave -1
    ret,

\ execute ( xt -- ) : the forth word. run the word at rbx + |xt| for either sign
\ (xt < 0 = immediate), consume the xt, and tail-jump so it returns to our
\ caller. normally compiled (via compile,) into words that supply an xt at run
\ time (vectored execution, ' foo execute, dispatch tables).
def execute ( xt -- )
    rdx rax mov,		\ rdx = xt
    rdx rdx test,
    3 #jns,			\ xt >= 0: skip the neg (xt already the offset)
    rdx neg,			\ xt < 0: rdx = -xt
    rdx rbx add,		\ rdx = rbx + |xt| = absolute address
    rax -8 [rbp] mov,		\ drop xt (rax = nos)
    rbp -8 #add,
    rdx jmp,			\ tail-jump to the word
\ compile a call to an xt if positive, else leave it
>COMPILE, :HEADER

\ Compile a relative call for a positive execution token.
def compile, ( xt  -- )
    rax rax test,
    1 #jg,			\ xt > 0: skip the ret, fall into the body
    ret,			\ xt <= 0: leave it
    rdx rax mov,
    rdx rbx add,		\ target = rbx + xt
    rcx $E8 #mov,
    0 [r12] rcx movb,
    rcx r12 mov,
    rcx 5 #add,
    rdx rcx sub,		\ rel32 = target - (r12+5)
    1 [r12] rdx movl,
    r12 5 #add,
    >CALL [r13] r12 mov,	\ ; tail-call contract
    rax -1 #mov,
    ret,
>ERROR :HEADER

\ Finish a handled token or restart after an invalid token.
def error ( -- )
    rax rax test,
    offset6 quit #jg,		\ rax > 0: unknown token, quit
    rax -8 [rbp] mov,		\ else drop the cell lookup pushed
    rbp -8 #add,
    ret,

\ compile code
def ,code ( n -- )
    0 [r12] rax mov,
    r12 8 #add,
    rax -8 [rbp] mov,	    \ compile drop
    rbp -8 #add,
    ret,

\ append a cell to the data segment ('DATA + >DATA), then bump >DATA.  (r13 is
\ the fixed header base, so we go through the 'DATA/>DATA fields, not r13 itself.)
def ,data ( n -- )
    rcx 'DATA [r13] mov,	    \ rcx = data base
    rdx >DATA [r13] mov,	    \ rdx = data offset
    rcx rdx add,		    \ rcx = base + offset (target address)
    0 [rcx] rax mov,		    \ *target = n
    rdx 8 #add,			    \ offset += one cell
    >DATA [r13] rdx mov,	    \ store the bumped offset back
    rax -8 [rbp] mov,		    \ drop
    rbp -8 #add,
    ret,

\ convert to literal
def lit, ( n -- )
    rcx $08C5834800458948 #mov, \ mov [rbp],rax ; add rbp,8
    0 [r12] rcx mov, r12 8 #add,
    rcx $B848 #mov,            \ mov rax,imm64
    0 [r12] rcx movl, r12 2 #add,
    0 [r12] rax mov, r12 8 #add,
    rax -8 [rbp] mov, rbp -8 #add, \ consume the compiler operand
    ret,
\ Compile a numeric literal: parse the token (at 'TIB+IN>, length #IN) as a
\ decimal, a leading '-' decimal, or a leading '$' hex number; compile it with
\ lit, and leave -1. leave 0 for an empty token, 1 if it is not a number.
\ a hex letter (char > '9') does $df and (clear bit 5: a-f or A-F -> A-F) then
\ 7 - ; then every digit does $30 - . a lone - or $ is a dictionary word, so
\ lookup catches it before number, is reached.
>NUMBER, :HEADER

\ Compile an unresolved decimal or hexadecimal numeric token.
def number, ( xt -- flag )
    rax rax test,
    1 #jz,                    \ only an unresolved lookup is numeric
    ret,
    r11 'TIB [r13] mov,
    r9 IN> [r13] mov,
    r11 r9 add,			\ r11 = token start
    r10 #IN [r13] mov,
    r10 r11 add,		\ r10 = token end
    r11 r10 cmp,
    1 #jne,			\ not empty: skip the ret
    ret,			\ empty token: leave 0
    rcx rcx xor,		\ accumulator = 0
    r8 10 #mov,			\ base = 10
    rdi rdi xor,		\ negative = 0
    r9 r9 xor,
    r9 0 [r11] movb,		\ first char
    r9 $2d #cmp,
    5 #je, patch		\ '-' : negative, advance past it
    rdi 1 #mov,
    r11 1 #add,
    resolve
    r9 r9 xor,
    r9 0 [r11] movb,		\ (maybe new) first char
    r9 $24 #cmp,
    5 #je, patch		\ '$' : base 16, advance past it
    r8 16 #mov,
    r11 1 #add,
    resolve
    'c				\ DL: digit-loop top
    r11 r10 cmp,
    5 #jl, patch		\ more chars: continue; else loop done
    r9 r9 xor,
    r9 0 [r11] movb,		\ char
    r9 $39 #cmp,
    5 #jg, patch		\ > '9' (a letter): adjust
    r9 $df #and,		\ clear bit 5: a-f or A-F -> A-F
    r9 7 #sub,			\ close the gap above '9'
    resolve
    r9 $30 #sub,		\ - '0' : digits and bridged letters
    r9 r8 cmp,
    11 #jb,			\ digit < base: valid, skip the fail block
    rax 1 #mov,			\ not a number
    ret,
    rax rcx mov,		\ acc
    r8 mul,			\ acc * base   (rdx:rax)
    rax r9 add,			\ + digit
    rcx rax mov,		\ acc = acc*base + digit
    r11 1 #add,			\ next char
    swap 'c 5 + - #jmp,		\ loop DL
    resolve			\ loop done
    rdi rdi test,
    3 #jz,			\ not negative: skip the neg
    rcx neg,			\ negate the accumulator
    0 [rbp] rax mov,		\ push the value for lit,
    rbp 8 #add,
    rax rcx mov,
    offset lit, #call,		\ compile a push of the value (consumes it)
    rax -1 #mov,		\ leave -1 (compiled a literal)
    ret,

\ set immediate
def mark-immediate ( -- )
    offset scratch> #call,  \ finish a pending primitive body before marking it
    rdx >LAST [r13] mov,
    rcx 0 [rdx] mov,
    rcx rcx test,
    3 #js,                    \ marking twice is harmless
    rcx neg,
    0 [rdx] rcx mov,
    offset >scratch #jmp,
immediate

\ A stable marker lets immediate redefine itself without calling an unfinished body.
def immediate ( -- )
    offset mark-immediate #jmp,
mark-immediate

\ redirect emission to scratch; idempotent while already diverted
\ >SCRATCH is 0 in code, the saved code cursor while in scratch
def [ ( -- )
    rcx >SCRATCH [r13] mov,
    rcx rcx test,
    offset6 >scratch #jz,	\ in code: divert (tail)
    ret,			\ already in scratch: leave the save alone
immediate

\ Close and run scratch; at a permanent cursor there is no fragment to run.
def ] ( -- )
    rcx >SCRATCH [r13] mov,
    rcx rcx test,
    offset6 scratch> #jnz,	\ in scratch: run the fragment (tail)
    ret,			\ permanent code / not diverted: nothing to do
immediate

\ emit an unnamed constant verb: push ; mov rax,n ; ret	 (19 bytes)
def const, ( n -- )
    rcx $08C5834800458948 #mov,	\ push:  mov [rbp],rax ; add rbp,8
    0 [r12] rcx mov,
    r12 8 #add,
    rcx $B848 #mov,		\ mov rax, imm64   (opcode 48 B8)
    0 [r12] rcx movl,
    r12 2 #add,
    0 [r12] rax mov,		\ the imm64 is n
    r12 8 #add,
    rcx $C3 #mov,		\ ret,
    0 [r12] rcx movb,
    r12 1 #add,
    rax -8 [rbp] mov,		\ drop n
    rbp -8 #add,
    ret,

\ data-relative fetch:  n = [r13+off]
def @d ( off -- n )
    rdx r13 mov,
    rdx rax add,
    rax 0 [rdx] mov,
    ret,

\ data-relative store:  [r13+off] = n
def !d ( n off -- )
    rdx r13 mov,
    rdx rax add,		\ rdx = r13 + off
    rax -8 [rbp] mov,		\ rax = n, drop off
    rbp -8 #add,
    0 [rdx] rax mov,		\ [r13+off] = n
    rax -8 [rbp] mov,		\ drop n
    rbp -8 #add,
    ret,

\ emit  call shadow ; jmp target   (10 bytes)
def ,stub ( shadow target -- )
    rcx $E8 #mov,
    0 [r12] rcx movb,
    rdx -8 [rbp] mov,		\ rdx = shadow
    rcx r12 mov,
    rcx 5 #add,
    rdx rcx sub,		\ rel32 = shadow - (r12+5)
    1 [r12] rdx movl,
    r12 5 #add,
    rcx $E9 #mov,
    0 [r12] rcx movb,
    rcx r12 mov,
    rcx 5 #add,
    rax rcx sub,		\ rel32 = target - (r12+5)
    1 [r12] rax movl,
    r12 5 #add,
    rax -16 [rbp] mov,		\ drop shadow and target
    rbp -16 #add,
    ret,

\ Record an org-relative xt; >LAST is an absolute dictionary address.
def entry, ( "name" -- )
    offset parse #call,     \ call parse
    rcx r12 mov, rcx rbx sub,
    0 [r14] rcx mov,        \ save relative xt in dict
    rcx #IN [r13] mov,      \ load #IN
    8 [r14] rcx mov,        \ save #IN in dict
    rdx IN> [r13] mov,
    rcx 'TIB [r13] mov, rdx rcx add,
    rcx 'SOURCE [r13] mov, rdx rcx sub, \ name offset is source-relative
    16 [r14] rdx mov,       \ save IN> in dict
    >LAST [r13] r14 mov,    \ visible now, including to recursive compilation
    r14 24 #add,             \ advance r14 past end
    ret,

\ begin a primitive definition: flush the previous body to code, record the
\ entry, then reopen scratch so this body's mnemonics run and emit to code
def def ( "name" -- )
    offset scratch> #call,         \ flush pending fragment, r12 -> code cursor
    offset entry, #call,    \ record the entry (xt = r12)
    offset >scratch #call,         \ reopen scratch for the body
    ret,
immediate

\ define a constant: a verb that pushes n
def constant ( n "name" -- )
    offset scratch> #call,		\ run the fragment: rax = n, r12 -> code
    offset entry, #call,	\ parse the name, lay the entry (xt = r12)
    offset const, #call,	\ emit  push ; mov rax,n ; ret   (consumes n)
    offset >scratch #call,		\ reopen scratch
    ret,
immediate

\ const is the spelling shared by the host and target constant sources.
def const ( n "name" -- )
    offset constant #jmp,
immediate

\ define a value: shadow (-- off) + get (call shadow ; jmp @d) + set (call shadow ; jmp !d)
def value ( n "name" -- )
    offset scratch> #call,		\ run the fragment: rax = n, r12 -> code
    r10 >DATA [r13] mov,	\ off = data frontier
    rdx r13 mov,
    rdx r10 add,
    0 [rdx] rax mov,		\ [r13+off] = n
    rdx r10 mov,
    rdx 8 #add,
    >DATA [r13] rdx mov,	\ >DATA += 8
    rax -8 [rbp] mov,		\ drop n
    rbp -8 #add,
    0 [rbp] rax mov,		\ push off
    rbp 8 #add,
    rax r10 mov,
    offset const, #call,	\ 1) shadow: const, of off
    offset entry, #call,	\ name the getter (xt = r12 = get stub)
    rcx r12 mov,
    rcx 19 #sub,		\ shadow is |const| bytes back
    rdx offset7 @d #lea,		\ @d absolute
    0 [rbp] rax mov, rbp 8 #add, rax rcx mov,	\ push shadow
    0 [rbp] rax mov, rbp 8 #add, rax rdx mov,	\ push @d
    offset ,stub #call,		\ 2) get: call shadow ; jmp @d
    rcx r12 mov,
    rcx 29 #sub,		\ shadow is |const|+|get| bytes back
    rdx offset7 !d #lea,		\ !d absolute
    0 [rbp] rax mov, rbp 8 #add, rax rcx mov,
    0 [rbp] rax mov, rbp 8 #add, rax rdx mov,
    offset ,stub #call,		\ 3) set: call shadow ; jmp !d
    offset >scratch #call,		\ reopen scratch
    ret,
immediate

\ here ( -- a ) : the current data frontier, absolute ('DATA + >DATA)
def here ( -- a )
    0 [rbp] rax mov, rbp 8 #add,	\ push
    rax 'DATA [r13] mov,		\ data base
    rcx >DATA [r13] mov,		\ data offset
    rax rcx add,			\ here = base + offset
    ret,

\ Advance data allocation; a source rebuild initializes positive reservations afresh.
def allot ( n -- )
    r8 rax mov,
    rax rax test, 5 #jg, patch
    rcx BUILD-CODE [r13] mov, rcx rcx test, 5 #jnz, patch
    rcx SNAPSHOT [r13] mov, rcx rcx test, 5 #jz, patch
    rdi 'DATA [r13] mov, rcx >DATA [r13] mov, rdi rcx add,
    rcx r8 mov, rax rax xor, cld, repe, stosb,
    resolve resolve resolve
    >DATA [r13] r8 add,
    rax -8 [rbp] mov, rbp -8 #add,	\ drop
    ret,

\ , ( n -- ) : compile a cell into the data segment at >DATA
def , ( n -- )
    offset ,data #jmp,			\ tail call: store n at here, bump >DATA

\ >dfa ( off -- addr ) : a data-segment offset -> its live absolute address.
\ the shared runtime for words made by create; rebase-safe, since 'DATA is read
\ from the header rather than baked.
def >dfa ( off -- addr )
    rcx 'DATA [r13] mov,
    rax rcx add,			\ addr = 'DATA[r13] + off
    ret,

\ create ( "name" -- ) : two parts (like value's getter) --
\   1) lay a definition (ala def): an unnamed shadow const holding the current
\      data offset, then the named stub  call shadow ; jmp >dfa
\   2) >dfa is the shared xt that turns that offset into here's address
\ so the created word returns its own data-field address, rebase-safe.
def create ( "name" -- )
    offset scratch> #call,			\ flush pending fragment, r12 -> code
    0 [rbp] rax mov, rbp 8 #add, rax >DATA [r13] mov,	\ push off = >DATA (frontier)
    offset const, #call,		\ shadow: unnamed const of off (19 bytes), consumes it
    offset entry, #call,		\ name the stub (xt = r12)
    rcx r12 mov, rcx 19 #sub,		\ shadow is |const,| = 19 bytes back
    rdx offset7 >dfa #lea,	\ >dfa absolute
    0 [rbp] rax mov, rbp 8 #add, rax rcx mov,	\ push shadow
    0 [rbp] rax mov, rbp 8 #add, rax rdx mov,	\ push >dfa
    offset ,stub #call,			\ stub: call shadow ; jmp >dfa
    offset >scratch #call,			\ reopen scratch
    ret,
immediate

\ variable ( "name" -- ) : create + reserve one cell
def variable ( "name" -- )
    offset create #call,		\ define the word (returns its data addr)
    0 [rbp] rax mov, rbp 8 #add, rax 8 #mov,	\ push 8
    offset allot #call,			\ reserve one cell
    ret,
immediate

\ set a value: plant  call set  at the current cursor
def to ( n "name" -- )
    offset lookup #call,	\ rax = getter xt, 0 if unknown
    \ todo: unknown name just quits for now; revisit error handling when we
    \ todo: have real tooling. for bootstrap we trust the programmer not to
    \ todo: 'to' an undefined name or a non-value, so this guard can even go.
    rax rax test,
    offset6 quit #jz,
    rdx rax mov,
    rdx rbx add,
    rdx 10 #add,		\ setter = rbx + getter + |get|
    rax -8 [rbp] mov,		\ drop the cell lookup pushed
    rbp -8 #add,
    rcx $E8 #mov,		\ plant  call setter  at r12
    0 [r12] rcx movb,
    rcx r12 mov,
    rcx 5 #add,
    rdx rcx sub,		\ rel32 = setter - (r12+5)
    1 [r12] rdx movl,
    r12 5 #add,
    ret,
immediate

\ Add a label in permanent code. Adjacent labels may share code or fall through.
def : ( "name" -- )
    offset scratch> #call,		\ run any pending fragment, r12 -> code
    offset entry, #call,	\ parse the name, lay the entry (xt = r12)
    ret,
immediate

\ rewrite the preceding call (E8) as a jmp (E9): a tail call
\ compile, owes us  >CALL [r13] r12 mov,  after each call it plants
def tailcall ( -- )
    rcx $E9 #mov,
    -5 [r12] rcx movb,		\ [r12-5] = E9
    rcx rcx xor,
    >CALL [r13] rcx mov,	\ consume it; a following ; must not re-fire
    ret,

\ Emit a return at the current cursor without changing emission context.
\ Returns can occur in branches; subsequent code and labels remain contiguous.
def ; ( -- )
    rcx $C3 #mov,
    0 [r12] rcx movb,
    r12 1 #add,
    ret,
immediate

\ tick: parse the next word and leave its xt (0 if not found) -- i.e. lookup.
\ non-immediate; used by compile-time words such as offset.
def ' ( "name" -- xt )
    offset lookup #jmp,		\ tail call: parse + search + push xt

\ Capture code references relative to RIP, then recover the signed xt using
\ the runtime code base. Moving the image preserves the instruction bytes.
def lit-xt, ( xt -- )
    \ Remember the sign; RIP-relative LEA names the absolute code address.
    r8 rax mov, r8 63 #sar,
    rdx rax mov, rdx rdx test, 3 #jns, rdx neg,
    rdx rbx add,
    rcx $08C5834800458948 #mov, 0 [r12] rcx mov, r12 8 #add, \ push old rax
    rcx $058D48 #mov, 0 [r12] rcx movl, r12 3 #add,         \ lea rax,[rip+disp32]
    rdx r12 sub, rdx 4 #sub, 0 [r12] rdx movl, r12 4 #add,
    rcx $D82948 #mov, 0 [r12] rcx movl, r12 3 #add,         \ sub rax,rbx -> xt
    r8 r8 test, 5 #jnz, patch
    rcx $D8F748 #mov, 0 [r12] rcx movl, r12 3 #add,         \ neg rax if immediate
    resolve
    rax -8 [rbp] mov, rbp -8 #add,
    ret,

\ immediate tick: compile the next word's xt as a literal into the definition
def ['] ( "name" -- )
    offset lookup #call,	\ xt on tos (old tos pushed below)
    offset lit-xt, #call,		\ compile a push of xt; consumes it
    ret,
immediate

\ Compile an image address as an offset from the runtime code base. Source
\ and data keep their layout relative to code, including during a rebuild.
def lit-address, ( a -- )
    rdx rax mov, rdx rbx sub,
    rcx $08C5834800458948 #mov, 0 [r12] rcx mov, r12 8 #add, \ push old rax
    rcx $838D48 #mov, 0 [r12] rcx movl, r12 3 #add,         \ lea rax,[rbx+disp32]
    0 [r12] rdx movl, r12 4 #add,
    rax -8 [rbp] mov, rbp -8 #add,
    ret,

\ s" ( "ccc<quote>" -- ) : compile a push of ( addr len ) for the text up to the
\ closing ".  string start = 'TIB + >IN + 1 (past the one delimiter space).  if
\ source-resident -- (addr - 'SOURCE) u< #SOURCE -- the address is used in place
\ (the source segment persists at run time); otherwise the input is transient
\ (scratch), so the bytes are copied to the data segment (at here, bumping >DATA)
\ and that copy's address is used. Emits an image-relative address and length.
\ Modeled on parse's
\ scan loop ( 'c loop top, 5 #jCC, patch breaks, resolve after ).
def s" ( -- )
    r9 >IN [r13] mov, r9 1 #add,		\ r9 = start offset (skip the delimiter space)
    r8 'TIB [r13] mov, r8 r9 add,		\ r8 = addr (absolute string start)  [keep]
    r11 r8 mov,					\ r11 = scan ptr
    rdx 'TIB [r13] mov, rcx #TIB [r13] mov, rdx rcx add,	\ rdx = 'TIB + #TIB (end bound)
    'c						\ SCAN loop top
    r11 rdx cmp, 5 #jb, patch			\ ptr < end: continue, else break
    rcx rcx xor, rcx 0 [r11] movb,		\ rcx = *ptr
    rcx $22 #cmp, 5 #jne, patch			\ byte <> '"' : continue, else break
    r11 1 #add, rot 'c 5 + - #jmp,			\ advance, loop
    resolve					\ quote break lands here
    resolve					\ end break lands here
    r10 r11 mov, r10 r8 sub,			\ r10 = len  [keep]
    rdx r11 mov, r9 'TIB [r13] mov, rdx r9 sub, rdx 1 #add,	\ offset past the quote
    >IN [r13] rdx mov,				\ advance >IN past the closing quote
    r9 'SOURCE [r13] mov,
    rdx r8 mov, rdx r9 sub,			\ rdx = addr - 'SOURCE
    r9 #SOURCE [r13] mov,
    rdx r9 cmp, 5 #jae, patch			\ scratch (u>=): copy; source (u<): skip copy
    rsi r8 mov,					\ src = addr
    rdi 'DATA [r13] mov, rdx >DATA [r13] mov, rdi rdx add,	\ rdi = here
    r8 rdi mov,					\ addr := here (the data copy)
    rdx r10 add, >DATA [r13] rdx mov,		\ >DATA += len
    rcx r10 mov, cld, repe, movsb,		\ copy len bytes (rep movsb)
    resolve					\ source-resident lands here
    0 [rbp] rax mov, rbp 8 #add, rax r10 mov,	\ push len
    0 [rbp] rax mov, rbp 8 #add, rax r8 mov,	\ push addr
    offset lit-address, #call,			\ compile a push of image-relative addr
    offset lit, #call,				\ compile a push of len
    ret,
immediate

\ token ( -- addr len ) : parse the next blank-delimited word, push its address
\ ('TIB + IN>) and length (#IN).  parse leaves the data stack alone.
def token ( -- addr len )
    offset parse #call,
    0 [rbp] rax mov, rbp 8 #add,		\ push (save old tos)
    rax 'TIB [r13] mov, rcx IN> [r13] mov, rax rcx add,	\ addr = 'TIB + IN>
    0 [rbp] rax mov, rbp 8 #add,		\ push addr
    rax #IN [r13] mov,				\ len = #IN
    ret,

\ parse-name ( -- addr len ) : same as token
def parse-name ( -- addr len )
    offset token #jmp,

\ [char] ( "c" -- ) : compile a push of the next word's first character
def [char] ( "c" -- )
    offset parse #call,
    rdx 'TIB [r13] mov, rcx IN> [r13] mov, rdx rcx add,	\ rdx = token address
    0 [rbp] rax mov, rbp 8 #add,		\ push (save old tos)
    rax rax xor, rax 0 [rdx] movb,		\ rax = first char (zero-extended)
    offset lit, #jmp,				\ compile a push of the char (tail call)
immediate

\ compare ( a1 u1 a2 u2 -- n ) : lexicographic string compare -> -1 / 0 / 1.
\ compares min(u1,u2) bytes (repe cmpsb); on a tie, the shorter string is less.
def compare ( a1 u1 a2 u2 -- n )
    r9  rax mov,				\ r9 = u2
    rdi -8 [rbp] mov,				\ rdi = a2
    r8  -16 [rbp] mov,				\ r8 = u1
    rsi -24 [rbp] mov,				\ rsi = a1
    rdx r8 mov, rdx r9 sub,			\ rdx = u1 - u2  (length-diff fallback)
    rcx r8 mov, r8 r9 cmp, 3 #jle, rcx r9 mov,	\ rcx = min(u1,u2)
    rax rax xor,				\ byte-diff default 0 (covers min==0)
    rcx rcx test, 5 #jne, patch			\ min != 0: compare bytes; else skip
    cld, repe, cmpsb,
    rax rax xor, r10 r10 xor,
    rax -1 [rsi] movb, r10 -1 [rdi] movb, rax r10 sub,	\ rax = b1 - b2 (at the mismatch)
    resolve					\ min==0 lands here (rax = 0)
    rax rax test, 3 #jne, rax rdx mov,		\ byte-diff==0 -> fall back to length diff
    r10 rax mov, r10 63 #sar, r10 1 #or,	\ r10 = (diff>>63)|1  = -1 or 1
    rax rax test, 3 #je, rax r10 mov,		\ diff != 0 -> take the sign; else leave 0
    rbp -24 #add,				\ drop 3 arg cells; n in rax (tos)
    ret,

\ number? ( a u -- n flag ) : parse a (optionally signed) decimal.  flag = -1 and
\ n = value on success, else flag = 0 (n = 0).  no base support -- decimal only.
\ the fail exits are inline early rets (skipped by a fixed-size jump), like
\ number,, so the only patch/resolve pairs ('-' skip, loop-bound) don't interleave.
def number? ( a u -- n flag )
    r11 -8 [rbp] mov,				\ r11 = a (start)
    r10 rax mov, r10 r11 add,			\ r10 = a + u (end)
    rcx rcx xor,				\ acc = 0
    rdi rdi xor,				\ negative = 0
    r11 r10 cmp, 8 #jne,			\ empty -> FAIL (skip the 8-byte fail block if not)
    rax rax xor, -8 [rbp] rax mov, ret,		\ FAIL: n=0 flag=0
    r9 r9 xor, r9 0 [r11] movb,			\ first char
    r9 $2d #cmp, 5 #je, patch			\ '-' : negative + advance; else skip
    rdi 1 #mov, r11 1 #add,
    resolve
    r11 r10 cmp, 8 #jb,
    rax rax xor, -8 [rbp] rax mov, ret,
    'c						\ digit-loop top
    r11 r10 cmp, 5 #jb, patch			\ ptr < end: continue; else loop done
    r9 r9 xor, r9 0 [r11] movb,			\ char
    r9 $30 #sub,				\ - '0'
    r9 10 #cmp, 8 #jb,				\ digit 0..9 (unsigned <10): continue; else FAIL
    rax rax xor, -8 [rbp] rax mov, ret,		\ FAIL: not a decimal digit
    rax rcx mov, r8 10 #mov, r8 mul,
    8 #jae, rax rax xor, -8 [rbp] rax mov, ret,
    rax r9 add,
    8 #jae, rax rax xor, -8 [rbp] rax mov, ret,
    rcx rax mov,				\ acc = acc*10 + digit, without overflow
    r11 1 #add,
    swap 'c 5 + - #jmp,				\ loop
    resolve					\ loop done (success)
    rdi rdi test, 3 #jz, rcx neg,		\ negative -> negate acc
    -8 [rbp] rcx mov,				\ n (nos) = acc
    rax -1 #mov,				\ flag (tos) = -1
    ret,

\ ============================================================================
\ structured control flow (if/then/else, do/loop)
\
\ These are the words asm.f (and higher layers) use BEFORE asm.f defines its own
\ copies, so the target core must already provide them (see FIRTH.md). They are
\ immediate compiling words: running one writes machine code straight to the code
\ cursor r12 (as const, / ,stub do) and keeps the forward/back ref on the data
\ stack across the eval loop. References are absolute addresses, matching the
\ shared assembler's mark/resolve convention. asm.f replaces these bootstrap
\ implementations without changing the reference representation.
\ ============================================================================
\ if ( -- ref ) : drop the flag; jz past the true branch; leave the jz ref
\ emits: 48 85 C0  48 8B 45 F8  48 8D 6D F8  0F 84 <rel32>   (test;drop;jz)
def if ( -- ref )
    rcx $48C08548 #mov, 0 [r12] rcx movl, r12 4 #add,	\ 48 85 C0 48
    rcx $48F8458B #mov, 0 [r12] rcx movl, r12 4 #add,	\ 8B 45 F8 48
    rcx $0FF86D8D #mov, 0 [r12] rcx movl, r12 4 #add,	\ 8D 6D F8 0F
    rcx $84 #mov, 0 [r12] rcx movb, r12 1 #add,		\ 84  (jz opcode done)
    r12 4 #add,						\ skip the rel32 placeholder
    0 [rbp] rax mov, rbp 8 #add, rax r12 mov,		\ push ref = r12 (past the jz)
    ret,
immediate

\ then ( ref -- ) : patch the pending jz/jmp rel32 at ref-4 to the cursor
def then ( ref -- )
    rdx r12 mov, rdx rax sub,				\ rdx = r12 - ref
    -4 [rax] rdx movl,					\ *(ref-4) = rel32
    rax -8 [rbp] mov, rbp -8 #add,			\ drop ref
    ret,
immediate

\ else ( ref1 -- ref2 ) : jmp past the false branch; patch ref1 jz to here; new ref
\ emits: E9 <rel32>   (jmp over the else body)
def else ( ref1 -- ref2 )
    rcx $E9 #mov, 0 [r12] rcx movb, r12 5 #add,		\ E9 + rel32 placeholder
    rdx r12 mov, rdx rax sub, -4 [rax] rdx movl,	\ patch ref1 jz -> here (r12)
    rax r12 mov,					\ new ref2 = r12 (the jmp)
    ret,
immediate

\ do ( -- ref ) : emit moving runtime (limit index) to the return stack; mark the body
\ emits: 48 8B 4D F8  51  50  48 8B 45 F0  48 83 C5 F0
def do ( -- ref )
    rcx $F84D8B48 #mov, 0 [r12] rcx movl, r12 4 #add,	\ mov rcx,[rbp-8]
    rcx $8B485051 #mov, 0 [r12] rcx movl, r12 4 #add,	\ push rcx; push rax; (mov..)
    rcx $8348F045 #mov, 0 [r12] rcx movl, r12 4 #add,	\ mov rax,[rbp-16]; (add..)
    rcx $C5 #mov, 0 [r12] rcx movb, r12 1 #add,		\ C5
    rcx $F0 #mov, 0 [r12] rcx movb, r12 1 #add,		\ F0  (add rbp,-16 done)
    0 [rbp] rax mov, rbp 8 #add, rax r12 mov,		\ push loop-top ref = r12
    ret,
immediate

\ loop ( ref -- ) : index++ ; jne back to ref while index<>limit; else drop the pair
\ emits: 48 8B 4C 24 00  48 FF C1  48 89 4C 24 00  48 3B 4C 24 08  0F 85 <rel32>  48 83 C4 10
def loop ( ref -- )
    rcx $244C8B48 #mov, 0 [r12] rcx movl, r12 4 #add,	\ mov rcx,[rsp]
    rcx $C1FF4800 #mov, 0 [r12] rcx movl, r12 4 #add,	\ 00 ; inc rcx
    rcx $244C8948 #mov, 0 [r12] rcx movl, r12 4 #add,	\ mov [rsp],rcx
    rcx $4C3B4800 #mov, 0 [r12] rcx movl, r12 4 #add,	\ 00 ; cmp rcx,..
    rcx $24 #mov, 0 [r12] rcx movb, r12 1 #add,		\ 24
    rcx $08 #mov, 0 [r12] rcx movb, r12 1 #add,		\ 08  (cmp rcx,[rsp+8] done)
    rcx $0F #mov, 0 [r12] rcx movb, r12 1 #add,		\ jne opcode 0F
    rcx $85 #mov, 0 [r12] rcx movb, r12 1 #add,		\ 85
    rdx rax mov, rdx r12 sub, rdx -4 #add,		\ rel32 = ref - (r12+4)
    0 [r12] rdx movl, r12 4 #add,			\ write the back rel32
    rcx $10C48348 #mov, 0 [r12] rcx movl, r12 4 #add,	\ add rsp,16  (drop the pair)
    rax -8 [rbp] mov, rbp -8 #add,			\ drop ref
    ret,
immediate

\ Comments consume source during compilation, including in scratch fragments.
def \ ( "rest-of-line" -- )
    rcx >IN [r13] mov,
    'c
    rdx #TIB [r13] mov, rcx rdx cmp, 5 #jl, patch
    r11 'TIB [r13] mov, r11 rcx add,
    r10 r10 xor, r10 0 [r11] movb,
    rcx 1 #add,
    r10 10 #cmp, 5 #jne, patch
    rot 'c 5 + - #jmp,
    resolve resolve
    >IN [r13] rcx mov,
    ret,
immediate

\ Consume through the closing parenthesis
def ( \ consume through the closing parenthesis )
    rcx >IN [r13] mov,
    'c
    rdx #TIB [r13] mov, rcx rdx cmp, 5 #jl, patch
    r11 'TIB [r13] mov, r11 rcx add,
    r10 r10 xor, r10 0 [r11] movb,
    rcx 1 #add,
    r10 41 #cmp, 5 #jne, patch
    rot 'c 5 + - #jmp,
    resolve resolve
    >IN [r13] rcx mov,
    ret,
immediate

\ Bootstrap backward control flow uses the data stack for compiler references.
def begin ( -- ref )
    0 [rbp] rax mov, rbp 8 #add, rax r12 mov,
    ret,
immediate

\ Emit an unconditional branch back to a loop reference.
def again ( ref -- )
    rcx $E9 #mov, 0 [r12] rcx movb,
    rax r12 sub, rax 5 #sub, 1 [r12] rax movl, r12 5 #add,
    rax -8 [rbp] mov, rbp -8 #add,
    ret,
immediate

\ Emit a conditional loop exit and retain the loop reference.
def while ( -- ref )
    offset if #jmp,
immediate

\ Branch back to the loop reference and resolve its exit.
def repeat ( begin-ref exit-ref -- )
    rax -8 [rbp] xchg,
    offset again #call,
    offset then #jmp,
immediate

\ The assembler shares the native emission cursor, including while scratch runs.
def code-offset ( -- n )
    0 [rbp] rax mov, rbp 8 #add, rax r12 mov, rax rbx sub,
    ret,

\ Set the emission cursor from a code-relative offset.
def code-offset! ( n -- )
    r12 rbx mov, r12 rax add,
    rax -8 [rbp] mov, rbp -8 #add,
    ret,

\ Return to the native caller.
def return
    ret,

\ Getter stubs are ten bytes, as required by to's setter convention.
def 'c
    offset code-offset #call, offset return #jmp,
    offset code-offset! #jmp,

\ Access the running image code base.
def 'code
    offset code-origin #call, offset return #jmp,

\ Offset parsing happens now; displacement arithmetic runs with the assembler.
def rel5 ( xt -- displacement )
    rax rax test, 3 #jns, rax neg,
    rax rbx add, rax r12 sub, rax 5 #sub,
    ret,

\ Calculate a displacement for a six-byte relative instruction.
def rel6 ( xt -- displacement )
    rax rax test, 3 #jns, rax neg,
    rax rbx add, rax r12 sub, rax 6 #sub,
    ret,

\ Emit a five-byte-instruction displacement for the named word.
def offset, ( "name" -- )
    offset lookup #call,
    offset lit-xt, #call,
    0 [rbp] rax mov, rbp 8 #add, rax offset7 rel5 #lea, rax rbx sub,
    offset compile, #call,
    rax -8 [rbp] mov, rbp -8 #add,
    ret,
immediate

\ Emit a six-byte-instruction displacement for the named word.
def offset6, ( "name" -- )
    offset lookup #call,
    offset lit-xt, #call,
    0 [rbp] rax mov, rbp 8 #add, rax offset7 rel6 #lea, rax rbx sub,
    offset compile, #call,
    rax -8 [rbp] mov, rbp -8 #add,
    ret,
immediate

\ Use the explicit parser implementations while replacing their public names.
\ Entries remain visible from def onward, so ordinary recursion still works.
def offset ( "name" -- )
    offset, offset, #jmp,
immediate

\ Compile a six-byte-instruction displacement for the named word.
def offset6 ( "name" -- )
    offset, offset6, #jmp,
immediate

\ Calculate a displacement for a seven-byte relative instruction.
def rel7 ( xt -- displacement )
    rax rax test, 3 #jns, rax neg,
    rax rbx add, rax r12 sub, rax 7 #sub,
    ret,

\ Emit a seven-byte-instruction displacement for the named word.
def offset7, ( "name" -- )
    offset lookup #call,
    offset lit-xt, #call,
    0 [rbp] rax mov, rbp 8 #add, rax offset7 rel7 #lea, rax rbx sub,
    offset compile, #call,
    rax -8 [rbp] mov, rbp -8 #add,
    ret,
immediate

\ Compile a seven-byte-instruction displacement for the named word.
def offset7 ( "name" -- )
    offset, offset7, #jmp,
immediate
