\ cross.f
\
\ Firth host cross-compiler (step 1): assemble the kernel into the image + a
\ firth dictionary, using asm.f as the host assembler.  SwiftForth *interprets*
\ the firth source: `def` records a dict entry at the current code offset 'c, the
\ asm mnemonics in the body emit via ,c, `offset`/`offset6` resolve calls against
\ the firth dict, and the control-flow words (if/then/patch/resolve) juggle refs
\ on the return stack (which survives the interpret loop).
\
\ NOTE on ordering: the firth dict words (fw-find etc.) use if/?do/loop and MUST
\ be defined BEFORE `include asm.f`, because asm.f redefines if/then/begin/... as
\ Firth's immediate words -- which would fire during SwiftForth's *compilation*
\ of these host words and corrupt the host.  The remaining host words use no
\ control flow, so they are safe after asm.f.
\
\ Run: sf cross.f     (reports how far the kernel assembles)

decimal

\ ---- firth dictionary (host; name -> xt + immediate flag) ----  [before asm.f]
1024 constant max-fw
create fw-name max-fw cells allot       \ pooled name address
create fw-len  max-fw cells allot       \ name length
create fw-xt   max-fw cells allot       \ code offset (xt)
create fw-imm  max-fw cells allot       \ immediate flag
0 value #fw
create npool $10000 allot  0 value np#

: +name ( caddr len -- a )              \ copy name into the pool, return its address
    npool np# +  dup >r  swap  dup np# + to np#  move  r> ;

: fw-add ( caddr len xt -- )
    #fw cells fw-xt + !                 \ fw-xt[#fw] = xt
    2dup +name #fw cells fw-name + !    \ fw-name[#fw] = pooled name
    nip #fw cells fw-len + !            \ fw-len[#fw] = len
    0 #fw cells fw-imm + !              \ not immediate
    1 +to #fw ;

: fw-find ( caddr len -- xt flag )      \ firth-dict lookup; newest first
    #fw 0 ?do
        2dup  #fw 1- i -  dup cells fw-name + @  swap cells fw-len + @
        compare 0= if
            2drop  #fw 1- i - cells fw-xt + @  -1  unloop exit
        then
    loop 2drop 0 0 ;

\ Save SwiftForth's native loop words -- asm.f below redefines begin/while/repeat
\ as Firth's immediate versions, but endcase's own drain loop still needs natives.
synonym <begin> begin  synonym <while> while  synonym <repeat> repeat

\ ---- host assembler ----
include asm.f                           \ redefines if/then/... (Firth's); emits via 'c/,c

\ ---- target image layout (mirrors build.f) ----
: const constant ;                      \ const.f constants -> host values (asm displacements)
2560 const |CODE|  512 const |DICT|  2560 const |SOURCE|  5120 const |DATA|
4096 const |PAGE|  512 const |STACK|  1 const |GUARD|
: pages |PAGE| * ;
|CODE| |DICT| + |SOURCE| + |GUARD| + |STACK| + |GUARD| + |STACK| +
|GUARD| + |STACK| + |GUARD| + |DATA| + pages constant |TARGET|
create 'image |TARGET| allot  'image |TARGET| erase
'image to 'code  0 to 'c                \ asm.f emits into the image code segment
|CODE| |DICT| + |SOURCE| + 3 |STACK| * + 4 |GUARD| * + pages 'image + constant 'HEADER

\ ---- host cross-compiler words (no control flow -> safe after asm.f) ----
: ' ( "name" -- xt )  bl word count fw-find drop ;      \ parse name, firth-dict lookup
: offset  ' 'c 5 + - ;                  \ rel32 for #call, / #jmp,  (overrides asm.f)
: offset6 ' 'c 6 + - ;                  \ rel32 for #jCC,
: def ( "name" -- )  bl word count 'c fw-add ;          \ record entry at 'c; body emits
: immediate  -1 #fw 1- cells fw-imm + ! ;               \ mark last entry immediate
: :HEADER ( off -- )  'c swap 'HEADER + ! ;             \ store 'c into header field off

\ ---- host control flow (refs on a control stack, not the return stack) ----
\ asm.f's control-flow words juggle compile-time refs on the *return* stack; that
\ works at Firth runtime (execute tail-jumps, no frame) but corrupts SwiftForth's
\ interpret loop (EXECUTE adds a frame).  These host overrides emit byte-identical
\ code but park the refs on csbuf instead, so the host interpret loop is undisturbed.
\ The image still gets asm.f's return-stack versions, which are correct at runtime.
create csbuf 256 cells allot  0 value csp
: >cs ( n -- ) csp cells csbuf + !  csp 1+ to csp ;
: cs> ( -- n ) csp 1- to csp  csp cells csbuf + @ ;
: cs@ ( -- n ) csp 1- cells csbuf + @ ;

: patch   $e9 ,c $cafebabe imm32, 'c >cs ;
: resolve 'c cs@ - 'code -4 + cs> + imm32! ;
: if      rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea, $cafebabe #jz, 'c >cs ;
: then    'c cs@ - 'code -4 + cs> + imm32! ;
: else    $cafebabe #jmp, 'c cs@ - 'code -4 + cs> + imm32! 'c >cs ;
: case    0 >cs ;
: of      -8 [rbp] rax cmp, rax -8 [rbp] mov, rbp -8 [rbp] lea, $cafebabe #jnz,
          'c >cs  rax -8 [rbp] mov, rbp -8 #add, ;
: endof   $cafebabe #jmp, 'c cs@ - 'code -4 + cs> + imm32! 'c >cs ;
: endcase rax -8 [rbp] mov, rbp -8 #add,  'c              \ ( target ) ; uses native loops
          <begin> cs> ?dup <while> over over - swap 'code + 4 - imm32! <repeat> drop ;
\ backward-ref loops (host begin/while/repeat MUST come after endcase above)
: begin   'c >cs ;
: again   cs@ 'c 5 + - #jmp, cs> drop ;
: until   rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea, cs@ 'c 6 + - #jz, cs> drop ;
: while   rax rax test, rax -8 [rbp] mov, rbp -8 [rbp] lea, $cafebabe #jz, 'c >cs ;
: repeat  cs> cs@ 'c 5 + - #jmp, cs> drop  dup 'c swap - swap 'code + -4 + imm32! ;
: do      rcx -8 [rbp] mov, rcx push, rax push, rax -16 [rbp] mov, rbp -16 #add, 'c >cs ;
: loop    rcx 0 [rsp] mov, rcx inc, 0 [rsp] rcx mov, rcx 8 [rsp] cmp,
          cs@ 'c 6 + - #jne, cs> drop rsp 16 #add, ;
: +loop   rcx rax mov, rax -8 [rbp] mov, rbp -8 #add,
          r8 0 [rsp] mov, r9 r8 mov, r8 8 [rsp] sub, r9 rcx add, 0 [rsp] r9 mov,
          r9 8 [rsp] sub, r8 r9 xor,  cs@ 'c 6 + - #jns, cs> drop rsp 16 #add, ;

\ ---- host colon compiler (alu.f) ----
\ alu.f's `: ... ; immediate` bodies are pure asm mnemonics (host words), so like
\ core.f's `def` primitives we lay the entry and let the body emit directly; `;`
\ plants a ret.  (These become callable primitives, not inline-immediate macros --
\ the metacircular inline form is deferred to runtime self-hosting.)
: host-colon ( "name" -- ) bl word count 'c fw-add ;   \ = def
: host-semi  ( -- )        $c3 ,c ;                     \ emit ret

\ ---- cross-compile the kernel ----
include const.f
include core.f

\ ---- ELF bake machinery (defined BEFORE the :/; hijack; needs SwiftForth's :) ----
\ Static ET_EXEC, one PT_LOAD per segment.  The code base maps at code-va and every
\ other segment at code-va + (its page offset), so the data/header lands at exactly
\ code-va + |HDROFF| -- matching what start computes (r13 = rbx + |HDROFF|).
$400000 constant elf-base
elf-base |PAGE| +         constant code-va     \ code base VA (= rbx after org,; ELF entry)
code-va |CODE| pages +    constant dict-va
dict-va |DICT| pages +    constant source-va
code-va |HDROFF| +        constant hdr-va      \ data/header VA; MUST equal code-va+|HDROFF|
source-va |SOURCE| pages + |GUARD| pages + constant ds-va
ds-va |STACK| pages + |GUARD| pages +      constant rs-va
create prologue |PAGE| allot  prologue |PAGE| erase
: c!! ( b off -- ) prologue + c! ;
: h!! ( h off -- ) >r dup $ff and r@ c!!  8 rshift r> 1+ c!! ;
: w!! ( w off -- ) >r dup $ffff and r@ h!!  16 rshift r> 2 + h!! ;
: x!! ( x off -- ) >r dup $ffffffff and r@ w!!  32 rshift r> 4 + w!! ;
: phdr ( type flags off vaddr filesz memsz align idx -- )
    56 * 64 + >r
    r@ 48 + x!!  r@ 40 + x!!  r@ 32 + x!!  dup r@ 24 + x!!
    r@ 16 + x!!  r@ 8 + x!!  r@ 4 + w!!  r> w!! ;

\ Hijack :/; for alu.f.  MUST be last -- no SwiftForth colon defs after this point.
synonym ; host-semi   synonym : host-colon
include alu.f

\ ---- boot word (M2): push 20, push 22, call the + primitive, sys_exit(sum=42) ----
'c constant boot-xt
def boot
    rax 20 #mov,				\ tos = 20
    0 [rbp] rax mov, rbp 8 #add, rax 22 #mov,	\ push 20 ; tos = 22   ( 20 22 )
    offset + #call,				\ + : tos = 20 + 22 = 42
    rdi rax mov,  rax 60 #mov,  syscall,	\ sys_exit(result)

cr ." cross-compiled: " #fw . ." firth words, code = " 'c . ." bytes" cr

\ ---- populate the image header (host writes land in the data/header region) ----
code-va 'c +            'CODE   'HEADER + !     \ code cursor (end of kernel+boot)
dict-va                'DICT   'HEADER + !     \ dict base (M1: empty)
source-va              'SOURCE 'HEADER + !     \ source base
ds-va                  DS0     'HEADER + !     \ rbp start (data stack base, grows up)
rs-va |STACK| pages +  RS0     'HEADER + !     \ rsp start (return stack top, grows down)
boot-xt                'MAIN   'HEADER + !     \ xt to run on boot

\ ---- ELF header ----
$7f 0 c!!  $45 1 c!!  $4c 2 c!!  $46 3 c!!  2 4 c!!  1 5 c!!  1 6 c!!  0 7 c!!
2 16 h!!  62 18 h!!  1 20 w!!  code-va 24 x!!  64 32 x!!  0 40 x!!  0 48 w!!
64 52 h!!  56 54 h!!  7 56 h!!  0 58 h!!  0 60 h!!  0 62 h!!
\ ---- program headers (PT_LOAD=1 ; flags R=4 W=2 X=1 ; align=|PAGE|) ----
1 4 0           elf-base   |PAGE|  |PAGE|          |PAGE| 0 phdr   \ ehdr+phdrs  R
1 7 |PAGE|      code-va    |PAGE|  |CODE| pages    |PAGE| 1 phdr   \ code  RWX (1 page of file)
1 6 0           dict-va    0       |DICT| pages    |PAGE| 2 phdr   \ dict  RW  (zero-fill)
1 6 0           source-va  0       |SOURCE| pages  |PAGE| 3 phdr   \ source RW (zero-fill)
1 6 |PAGE| 2 *  hdr-va     |PAGE|  |DATA| pages    |PAGE| 4 phdr   \ data  RW  (header page)
1 6 0           ds-va      0       |STACK| pages   |PAGE| 5 phdr   \ ds-stack RW (zero-fill)
1 6 0           rs-va      0       |STACK| pages   |PAGE| 6 phdr   \ rs-stack RW (zero-fill)

\ ---- write ./firth : [ehdr page][code page][header page] ----
s" firth" w/o bin create-file throw value fd
prologue |PAGE| fd write-file throw             \ file 0       : ehdr + phdrs
'image |PAGE| fd write-file throw               \ file |PAGE|  : code (image+0)
'image |HDROFF| + |PAGE| fd write-file throw    \ file 2|PAGE| : header (image+|HDROFF|)
fd close-file throw
cr ." baked ./firth : entry=" code-va . ." hdr-va=" hdr-va . ." boot-xt=" boot-xt . cr
bye
