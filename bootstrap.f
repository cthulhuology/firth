
\ bootstrap.f
\
\ Firth host cross-compiler (step 1): assemble the kernel into the image + a
\ firth dictionary, using asm.f as the host assembler.  SwiftForth *interprets*
\ the firth source: `def` records a dict entry at the current code offset 'c, the
\ asm mnemonics in the body emit via ,c, `offset`/`offset6` resolve calls against
\ the firth dict, and the control-flow words (if/then/patch/resolve) juggle refs
\ on the data stack, separate from machine return addresses.
\
\ NOTE on ordering: the firth dict words (fw-find etc.) use if/?do/loop and MUST
\ be defined BEFORE `include asm.f`, because asm.f redefines if/then/begin/... as
\ Firth's immediate words -- which would fire during SwiftForth's *compilation*
\ of these host words and corrupt the host.  The remaining host words use no
\ control flow, so they are safe after asm.f.
\
\ Run: sf bootstrap.f     (reports how far the kernel assembles)
decimal
include ansi.f

\ ---- firth dictionary (host; name -> xt + immediate flag) ----  [before asm.f]
\ Set the max-fw constant.
1024 constant max-fw

\ Pooled name address
create fw-name max-fw cells allot       \ pooled name address

\ Name length
create fw-len  max-fw cells allot       \ name length

\ Code offset (xt)
create fw-xt   max-fw cells allot       \ code offset (xt)

\ Immediate flag
create fw-imm  max-fw cells allot       \ immediate flag

\ Initialize the #fw state.
0 value #fw

\ Reserve storage for npool.
create npool $10000 allot

\ Initialize the np# state.
0 value np#

\ Copy name into the pool, return its address
: +name ( caddr len -- a )              \ copy name into the pool, return its address
    npool np# +  dup >r  swap  dup np# + to np#  move  r> ;

\ Append a name and execution token to the host target dictionary.
: fw-add ( caddr len xt -- )
    #fw cells fw-xt + !                 \ fw-xt[#fw] = xt
    2dup +name #fw cells fw-name + !    \ fw-name[#fw] = pooled name
    nip #fw cells fw-len + !            \ fw-len[#fw] = len
    0 #fw cells fw-imm + !              \ not immediate
    1 +to #fw ;

\ Firth-dict lookup; newest first
: fw-find ( caddr len -- xt flag )      \ firth-dict lookup; newest first
    #fw 0 ?do
        2dup  #fw 1- i -  dup cells fw-name + @  swap cells fw-len + @
        compare 0= if
            2drop  #fw 1- i - cells fw-xt + @  -1  unloop exit
        then
    loop 2drop 0 0 ;

\ ---- host assembler ----
\ SwiftForth owns cursor storage; the target kernel supplies cursor accessors.
0 value 'c

\ Access the running image code base.
0 value 'code

\ Return the running image code base.
: code-origin 'code ;

\ Return the origin of the image currently being assembled.
: assembly-origin 'code ;
include asm.f                           \ redefines if/then/... (Firth's); emits via 'c/,c

\ ---- target image layout (mirrors build.f) ----
\ Create a shared host or target named constant.
: const constant ;                      \ const.f constants -> host values (asm displacements)

\ Set the |CODE| constant.
2560 const |CODE|

\ Set the |DICT| constant.
512 const |DICT|

\ Set the |SOURCE| constant.
2560 const |SOURCE|

\ Set the |DATA| constant.
5120 const |DATA|

\ Set the |PAGE| constant.
4096 const |PAGE|

\ Set the |STACK| constant.
512 const |STACK|

\ Set the |GUARD| constant.
1 const |GUARD|

\ Convert pages to bytes.
: pages |PAGE| * ;

\ Set the |TARGET| constant.
|CODE| |DICT| + |SOURCE| + 3 |STACK| * + 4 |GUARD| * + |DATA| + pages constant |TARGET|

\ Reserve storage for 'image.
create 'image |TARGET| allot  'image |TARGET| erase
'image to 'code  0 to 'c                \ asm.f emits into the image code segment

\ Set the 'HEADER constant.
|CODE| |DICT| + |SOURCE| + 3 |STACK| * + 4 |GUARD| * + pages 'image + constant 'HEADER

\ ---- host cross-compiler words (no control flow -> safe after asm.f) ----
\ Parse name, firth-dict lookup
: ' ( "name" -- xt )  bl word count fw-find drop ;      \ parse name, firth-dict lookup

\ Rel32 for #call, / #jmp,
: offset  ' 'c 5 + - ;                  \ rel32 for #call, / #jmp,

\ Compile a seven-byte-instruction displacement for the named word.
: offset7 ' 'c 7 + - ;

\ Rel32 for #jCC,
: offset6 ' 'c 6 + - ;                  \ rel32 for #jCC,

\ Emit the offset instruction encoding.
: offset, offset ;

\ Compile the named target word's execution token as a literal.
: ['] ' ;

\ Record entry at 'c; body emits
: def ( "name" -- )  bl word count 'c fw-add ;          \ record entry at 'c; body emits

\ Mark last entry immediate
: immediate  -1 #fw 1- cells fw-imm + ! ; \ mark last entry immediate

\ Mark the latest target dictionary entry as immediate.
: mark-immediate immediate ;

\ Store 'c into header field off
: :HEADER ( off -- )  'c swap 'HEADER + ! ;             \ store 'c into header field off
\ Interpret shared assembling words through the host compatibility shim.
ansi-assembler-controls

\ ---- host colon compiler (alu.f) ----
\ Assemble each alu body, then build its immediate compilation behavior:
\ a callable emitter that copies those instruction bytes to the active cursor.
\ Running + during compilation emits addition; it does not add compiler data.
0 value alu-start

\ Create a visible target colon label at the emission cursor.
: host-colon ( "name" -- ) 'c to alu-start bl word count 'c fw-add ;   \ = def

\ Emit a native return instruction for the target colon body.
: host-semi ( -- )
    'c alu-start - >r
    'c #fw 1- cells fw-xt + !
    r> 0 <do>
        rcx 'code alu-start + <i> + c@ #mov,
        0 [r12] rcx movb, r12 1 #add,
    <loop>
    ret, ;                     \ emit ret
\ ---- cross-compile the kernel ----
include const.f
include core.f
include libdl.f

\ ---- ELF bake machinery (defined BEFORE the :/; hijack; needs SwiftForth's :) ----
\ Static ET_EXEC, one PT_LOAD per segment.  The code base maps at code-va and every
\ other segment at code-va + (its page offset), so the data/header lands at exactly
\ code-va + |HDROFF| -- matching what start computes (r13 = rbx + |HDROFF|).
$400000 constant elf-base

\ Return the preferred ELF code mapping address.
elf-base |PAGE| +         constant code-va     \ code base VA (= rbx after org,; ELF entry)

\ Calculate the preferred dictionary mapping address.
code-va |CODE| pages +    constant dict-va

\ Calculate the preferred source mapping address.
dict-va |DICT| pages +    constant source-va

\ Data/header VA; MUST equal code-va+|HDROFF|
code-va |HDROFF| +        constant hdr-va      \ data/header VA; MUST equal code-va+|HDROFF|

\ Calculate the data-stack mapping address.
source-va |SOURCE| pages + |GUARD| pages + constant ds-va

\ Calculate the return-stack mapping address.
ds-va |STACK| pages + |GUARD| pages +      constant rs-va

\ Reserve storage for prologue.
create prologue |PAGE| allot  prologue |PAGE| erase

\ Store one byte in the image buffer at a file offset.
: c!! ( b off -- ) prologue + c! ;

\ Store a little-endian 16-bit field in the image buffer.
: h!! ( h off -- ) >r dup $ff and r@ c!!  8 rshift r> 1+ c!! ;

\ Store a little-endian 32-bit field in the image buffer.
: w!! ( w off -- ) >r dup $ffff and r@ h!!  16 rshift r> 2 + h!! ;

\ Store a little-endian 64-bit field in the image buffer.
: x!! ( x off -- ) >r dup $ffffffff and r@ w!!  32 rshift r> 4 + w!! ;

\ Write an ELF program header in the host image buffer.
: phdr ( type flags off vaddr filesz memsz align idx -- )
    56 * 64 + >r
    r@ 48 + x!!  r@ 40 + x!!  r@ 32 + x!!  dup r@ 24 + x!!
    r@ 16 + x!!  r@ 8 + x!!  r@ 4 + w!!  r> w!! ;

\ Assemble the arithmetic compilation words, then restore host definitions.
synonym ; host-semi

\ Use host-colon as the host implementation of :.
synonym : host-colon
include alu.f

\ Use host: as the host implementation of :.
synonym : host:

\ Use host; as the host implementation of ;.
synonym ; host;
bootstrap-library 0= [if]

\ ELF startup smoke test only. tests/image.f exercises self-compilation.
'c constant boot-xt

\ Emit the standalone bootstrap smoke entry point.
def boot
    rax 20 #mov,				\ tos = 20
    0 [rbp] rax mov, rbp 8 #add, rax 22 #mov,	\ push 20 ; tos = 22   ( 20 22 )
    rax -8 [rbp] add, rbp -8 #add,
    rdi rax mov,  rax 60 #mov,  syscall,	\ sys_exit(result)

\ Set the code-size constant.
'c |PAGE| 1- + |PAGE| / |PAGE| * constant code-size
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
2 16 h!!  62 18 h!!  1 20 w!!  code-va ' start + 24 x!!  64 32 x!!  0 40 x!!  0 48 w!!
64 52 h!!  56 54 h!!  7 56 h!!  0 58 h!!  0 60 h!!  0 62 h!!
\ ---- program headers (PT_LOAD=1 ; flags R=4 W=2 X=1 ; align=|PAGE|) ----
1 4 0           elf-base   |PAGE|  |PAGE|          |PAGE| 0 phdr   \ ehdr+phdrs  R
1 7 |PAGE|      code-va    code-size |CODE| pages    |PAGE| 1 phdr   \ code RWX (all assembled pages)
1 6 0           dict-va    0       |DICT| pages    |PAGE| 2 phdr   \ dict  RW  (zero-fill)
1 6 0           source-va  0       |SOURCE| pages  |PAGE| 3 phdr   \ source RW (zero-fill)
1 7 |PAGE| code-size + hdr-va     |PAGE|  |DATA| pages    |PAGE| 4 phdr   \ header and scratch RWX
1 6 0           ds-va      0       |STACK| pages   |PAGE| 5 phdr   \ ds-stack RW (zero-fill)
1 6 0           rs-va      0       |STACK| pages   |PAGE| 6 phdr   \ rs-stack RW (zero-fill)

\ ---- write the bootstrap destination: [ehdr page][code pages][header page] ----
\ Initialize the fd state.
bootstrap-output w/o bin create-file throw value fd
prologue |PAGE| fd write-file throw             \ file 0       : ehdr + phdrs
'image code-size fd write-file throw           \ complete kernel and emitters
'image |HDROFF| + |PAGE| fd write-file throw    \ header follows code pages
fd close-file throw
cr ." baked " bootstrap-output type ."  : entry=" code-va . ." hdr-va=" hdr-va . ." boot-xt=" boot-xt . cr
bye
[then]
