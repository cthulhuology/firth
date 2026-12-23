
\ elf.f
\
\ Emit a dynamically-linked x86-64 ELF executable with libdl support.
\
\ Phase-5 ELF writer.  For now it builds a self-contained *proof* program (not
\ yet the full Firth image): the binary links libc, calls __libc_start_main for
\ libc init, then dlopen()s a test .so, dlsym()s a function and returns its
\ result.  The dynamic-link machinery here -- .interp / .hash / .dynsym /
\ .dynstr / .rela.dyn (R_X86_64_GLOB_DAT) / .dynamic + the resolved imports
\ table -- is exactly what the full image needs.  The imports table is the
\ LIBDL table  [ __libc_start_main dlopen dlsym dlclose dlerror ]  so Firth's
\ LIBDL header field = imports-table-VA + 8  (then [LIBDL+0]=dlopen,
\ [LIBDL+8]=dlsym, [LIBDL+16]=dlclose, [LIBDL+24]=dlerror -- the dl* layout).
\
\ The startup code is hand-assembled to bytes (Firth's asm.f is not a host lib),
\ modeled on ~/forth/native (GLOB_DAT imports + loader table) and
\ ~/forth/minimal/forth-elf.f (field layout).  Run on the SwiftForth host:
\
\   cc -shared -fPIC -o libtest.so test.c
\   sf elf.f ; chmod +x firth-elf
\   LD_LIBRARY_PATH=. ./firth-elf ; echo $?     \ -> 5 = firth_add(2,3)
decimal
include ansi.f

\ --- image buffer + little-endian stores at file offsets ---
\ Set the imgsize constant.
$2000 constant imgsize

\ Reserve storage for img.
create img imgsize allot
img imgsize erase

\ Store one byte in the image buffer at a file offset.
: c!! ( byte off -- ) img + c! ;

\ Store a little-endian 16-bit field in the image buffer.
: h!! ( half off -- ) >r dup $ff and r@ c!!  8 rshift $ff and r> 1+ c!! ;

\ Store a little-endian 32-bit field in the image buffer.
: w!! ( word off -- ) >r dup $ffff and r@ h!!  16 rshift $ffff and r> 2 + h!! ;

\ Store a little-endian 64-bit field in the image buffer.
: x!! ( xword off -- ) >r dup $ffffffff and r@ w!!  32 rshift r> 4 + w!! ;

\ Buffer is zeroed -> strings are NUL terminated
: str!! ( addr len off -- ) img + swap move ;	\ buffer is zeroed -> strings are NUL terminated

\ --- fixed load layout (ET_EXEC at 0x400000; file offset == vaddr - base) ---
\ Set the base constant.
$400000 constant base

\ Convert an ELF file offset to its mapped virtual address.
: va ( off -- vaddr ) base + ;

\ "/lib64/ld-linux-x86-64.so.2"
$100  constant interp-off	\ "/lib64/ld-linux-x86-64.so.2"

\ Set the hash-off constant.
$200  constant hash-off

\ 6 syms x 24
$300  constant dynsym-off	\ 6 syms x 24

\ Set the dynstr-off constant.
$400  constant dynstr-off

\ 5 relocs x 24
$500  constant rela-off		\ 5 relocs x 24

\ 10 tags x 16
$600  constant dynamic-off	\ 10 tags x 16

\ Imports table: 5 slots x 8
$700  constant got-off		\ imports table: 5 slots x 8

\ "libtest.so\0firth_add\0"
$800  constant strs-off		\ "libtest.so\0firth_add\0"

\ _start
$1000 constant text-off		\ _start

\ Main
$1080 constant main-off		\ main

\ Set the symsz constant.
24 constant symsz

\ Set the relasz constant.
24 constant relasz

\ __libc_start_main
got-off      va constant lsm-slot	\ __libc_start_main

\ Set the dlopen-slot constant.
got-off 8  + va constant dlopen-slot

\ Set the dlsym-slot constant.
got-off 16 + va constant dlsym-slot

\ Set the dlclose-slot constant.
got-off 24 + va constant dlclose-slot

\ Set the dlerror-slot constant.
got-off 32 + va constant dlerror-slot

\ --- dynamic string table (returns each name's offset) ---
\ Initialize the dynstr-len state.
0 value dynstr-len

\ Append a NUL-terminated name to the dynamic string table.
: +str ( addr len -- stroff )
    dynstr-len >r
    2dup dynstr-off r@ + str!!
    nip 1+ r@ + to dynstr-len
    r> ;
1 to dynstr-len				\ leading NUL

\ Set the n-lsm constant.
s" __libc_start_main" +str constant n-lsm

\ Set the n-dlopen constant.
s" dlopen"            +str constant n-dlopen

\ Set the n-dlsym constant.
s" dlsym"             +str constant n-dlsym

\ Set the n-dlclose constant.
s" dlclose"           +str constant n-dlclose

\ Set the n-dlerror constant.
s" dlerror"           +str constant n-dlerror

\ Set the n-libc constant.
s" libc.so.6"         +str constant n-libc

\ --- one undefined FUNC symbol + its R_X86_64_GLOB_DAT relocation ---
\ Initialize the sym# state.
1 value sym#

\ Create an undefined function symbol and its GOT relocation.
: import ( nameoff -- )
    sym# symsz * dynsym-off + >r
    r@ w!!				\ st_name
    $12 r@ 4 + c!!			\ st_info = (STB_GLOBAL<<4)|STT_FUNC
    0 r@ 6 + h!!  0 r@ 8 + x!!  0 r@ 16 + x!!	\ shndx=UNDEF, value=0, size=0
    r> drop
    sym# 1- relasz * rela-off + >r
    got-off sym# 1- 8 * + va  r@ x!!	\ r_offset = GOT slot VA
    sym# 32 lshift 6 or  r@ 8 + x!!	\ r_info = (sym<<32)|R_X86_64_GLOB_DAT(6)
    0 r> 16 + x!!			\ r_addend = 0
    sym# 1+ to sym# ;

\ --- one 16-byte dynamic tag ---
\ Initialize the dyn# state.
0 value dyn#

\ Append a dynamic-linker tag and value.
: tag ( val dtag -- )
    dyn# 16 * dynamic-off + >r
    r@ x!!  r> 8 + x!!
    dyn# 1+ to dyn# ;

\ ====================================================================
\ startup code (hand-assembled x86-64), emitted into img at text-off
\ ====================================================================
\ Initialize the cp state.
text-off value cp

\ Emit the b instruction encoding.
: b,   ( byte -- ) cp c!!  cp 1+ to cp ;

\ Emit the i32 instruction encoding.
: i32, ( n -- ) dup $ff and b,  8 rshift dup $ff and b,  8 rshift dup $ff and b,  8 rshift $ff and b, ;

\ Emit the i64 instruction encoding.
: i64, ( n -- ) dup i32,  32 rshift i32, ;

\ Mov r11,slot ; mov r11,[r11] ; call r11
: @slot, ( slotVA -- ) \ mov r11,slot ; mov r11,[r11] ; call r11
    $49 b, $BB b, i64,  $4D b, $8B b, $1B b,  $41 b, $FF b, $D3 b, ;
\ _start : glibc crt0 -> __libc_start_main(main, argc, argv, 0,0,rtld_fini,stack_end)
$48 b, $31 b, $ED b,			\ xor rbp,rbp
$49 b, $89 b, $D1 b,			\ mov r9,rdx          (rtld_fini)
$5E b,					\ pop rsi             (argc)
$48 b, $89 b, $E2 b,			\ mov rdx,rsp         (argv)
$48 b, $83 b, $E4 b, $F0 b,		\ and rsp,-16
$50 b,					\ push rax            (padding)
$54 b,					\ push rsp            (stack_end)
$45 b, $31 b, $C0 b,			\ xor r8,r8           (fini)
$48 b, $31 b, $C9 b,			\ xor rcx,rcx         (init)
$48 b, $BF b, main-off va i64,		\ mov rdi, main
lsm-slot @slot,				\ call __libc_start_main
$F4 b,					\ hlt (unreachable)
\ main : return firth_add(2,3) after dlopen/dlsym of libtest.so
main-off to cp
$48 b, $83 b, $EC b, $08 b,		\ sub rsp,8  (16-align)
$48 b, $BF b, strs-off va i64,		\ mov rdi, "libtest.so"
$BE b, 2 i32,				\ mov esi, RTLD_NOW
dlopen-slot @slot,			\ call dlopen
$48 b, $89 b, $C3 b,			\ mov rbx,rax  (handle)
$48 b, $89 b, $DF b,			\ mov rdi,rbx
$48 b, $BE b, strs-off 11 + va i64,	\ mov rsi, "firth_add"
dlsym-slot @slot,			\ call dlsym
$BF b, 2 i32,				\ mov edi,2
$BE b, 3 i32,				\ mov esi,3
$FF b, $D0 b,				\ call rax     (firth_add)
$48 b, $83 b, $C4 b, $08 b,		\ add rsp,8
$C3 b,					\ ret -> __libc_start_main exits with eax

\ End of code = total file size
cp constant filesize			\ end of code = total file size
\ ====================================================================
\ ELF header
\ ====================================================================
$7f 0 c!!  69 1 c!!  76 2 c!!  70 3 c!!	\ 0x7f 'E' 'L' 'F'
2 4 c!!  1 5 c!!  1 6 c!!  0 7 c!!	\ ELFCLASS64, LE, version 1, SysV ABI
2 16 h!!				\ e_type   = ET_EXEC
62 18 h!!				\ e_machine= x86-64
1 20 w!!				\ e_version
text-off va 24 x!!			\ e_entry
64 32 x!!				\ e_phoff
0 40 x!!				\ e_shoff
0 48 w!!				\ e_flags
64 52 h!!				\ e_ehsize
56 54 h!!				\ e_phentsize
3 56 h!!				\ e_phnum
0 58 h!!  0 60 h!!  0 62 h!!		\ e_shentsize, e_shnum, e_shstrndx

\ program headers (type flags offset vaddr filesz align idx)
: phdr ( type flags offset vaddr filesz align idx -- )
    56 * 64 + >r
    r@ 48 + x!!
    dup r@ 40 + x!!  r@ 32 + x!!		\ filesz -> memsz & filesz
    dup r@ 24 + x!!  r@ 16 + x!!		\ vaddr  -> paddr  & vaddr
    r@ 8 + x!!  r@ 4 + w!!  r> w!! ;
1 7 0 base          filesize            $1000 0 phdr	\ LOAD  RWX  whole file
3 4 interp-off  interp-off va  28       1     1 phdr	\ INTERP
2 6 dynamic-off dynamic-off va 160      8     2 phdr	\ DYNAMIC (10 tags x 16)
\ .interp
s" /lib64/ld-linux-x86-64.so.2" interp-off str!!
\ .hash (nbucket=1, nchain=6 -- enough for UNDEF imports)
1 hash-off w!!  6 hash-off 4 + w!!
\ .dynsym + .rela.dyn (loader-table order)
n-lsm import  n-dlopen import  n-dlsym import  n-dlclose import  n-dlerror import
\ .dynamic
n-libc 1 tag			\ DT_NEEDED libc.so.6
hash-off va 4 tag		\ DT_HASH
dynstr-off va 5 tag		\ DT_STRTAB
dynsym-off va 6 tag		\ DT_SYMTAB
dynstr-len 10 tag		\ DT_STRSZ
24 11 tag			\ DT_SYMENT
rela-off va 7 tag		\ DT_RELA
120 8 tag			\ DT_RELASZ (5*24)
24 9 tag			\ DT_RELAENT
0 0 tag				\ DT_NULL
\ strings
s" libtest.so" strs-off str!!
s" firth_add"  strs-off 11 + str!!

\ ====================================================================
\ write the file
\ ====================================================================
\ Initialize the elf-fd state.
elf-output w/o bin create-file throw value elf-fd
img filesize elf-fd write-file throw
elf-fd close-file throw
." wrote firth-elf, " filesize . ." bytes" cr
bye

