\ build.f
\
\ bootstrap building the image

include asm.f

\ use swiftfort dict for bootstrap constants
: const constant ;

\ maximum value consts  (pages; no real segment smaller than 2MB = 512 pages)
\ 256  const |TIB|      \ max size of TIB in bytes, redef same value
2560 const |CODE|     \ code pages      (10 MB)
512  const |DICT|     \ dictionary pages (2 MB)
2560 const |SOURCE|   \ source pages    (10 MB)
5120 const |DATA|     \ data pages      (20 MB; data dwarfs code in real programs)
4096 const |PAGE|     \ page size in bytes
1    const |SCRATCH|  \ 1 page
512  const |STACK|    \ pages per stack  (2 MB)
1    const |GUARD|    \ 1 page per guard

\ size of pages in bytes
: pages |PAGE| * ;

\ switch compilation to taget image

|CODE| |DICT| + |SOURCE| + 
|GUARD| + |STACK| + 
|GUARD| + |STACK| +
|GUARD| + |STACK| + 
|GUARD| + |DATA| + 
pages const |TARGET|

CREATE 'image 
	|TARGET| allot
	'image |TARGET| erase
	'image to 'code

|CODE| pages 'code +       value 'dict
|DICT| pages 'dict +       value 'source
|SOURCE| pages 'source +   value 'dsguard
|GUARD| pages 'dsguard +   value 'datastack
|STACK| pages 'datastack + value 'rsguard
|GUARD| pages 'rsguard +   value 'rsstack
|STACK| pages 'rsstack +   value 'sigguard
|GUARD| pages 'sigguard +  value 'sigstack
|STACK| pages 'sigstack +  value 'dataguard
|GUARD| pages 'dataguard + value 'data	
|DATA| pages 'data +       value 'end

: memory.layout
	cr
	." Memory Layout " cr
	." ============= " cr
        ." label   offset  pages size " cr
	." code:   " 'code  . ." " |CODE| . ."   " 'dict 'code - . cr 
	." dict:   " 'dict  . ." " |DICT| . ."   " 'source 'dict - .  cr
	." source: " 'source  . ." " |SOURCE| . ."   " 'datastack 'source - 1 pages - . cr
        ." ----    " cr
	." ds:     " 'datastack  . ." " |STACK| . ."     " 'rsguard 'datastack - . cr
	." ----    " cr
	." rs:     " 'rsstack  . ." " |STACK| . ."     " 'sigguard 'rsstack - . cr
	." ----    " cr
	." ss:     " 'sigstack  . ." " |STACK| . ."     " 'dataguard 'sigstack - . cr
	." ----    " cr
	." data:   " 'data  . ." " |DATA| . ."  " 'end 'data - . cr
	;

memory.layout

0 value source.read

: source.file
	bl word count 2dup type cr r/o open-file throw >r
	'source source.read + |SOURCE| pages r@ read-file throw ." read " dup .
	source.read + to source.read ." " source.read . cr
	r> close-file throw ;
	
: source.print
	'source source.read type cr ;

: def ;

source.file core.f
source.file const.f
source.file asm.f

\ ====================================================================
\ bake a real executable: ELF + dynamic + libdl wrapper around the image.
\ The code segment holds a minimal startup (libc init + dlopen proof); the
\ kernel cross-compile will fill real code + bake the header + LIBDL later.
\ One PT_LOAD: file = [prologue][startup], mem = [prologue][whole image].
\ ====================================================================
$400000 constant elf-base
$1000   constant prologue		\ ELF header + dynamic tables + GOT + strings (1 page)

create elfhdr prologue allot  elfhdr prologue erase
: c!! ( b off -- ) elfhdr + c! ;
: h!! ( h off -- ) >r dup $ff and r@ c!!  8 rshift $ff and r> 1+ c!! ;
: w!! ( w off -- ) >r dup $ffff and r@ h!!  16 rshift $ffff and r> 2 + h!! ;
: x!! ( x off -- ) >r dup $ffffffff and r@ w!!  32 rshift r> 4 + w!! ;
: str!! ( a u off -- ) elfhdr + swap move ;

$100 constant interp-off  $200 constant hash-off  $300 constant dynsym-off
$400 constant dynstr-off  $500 constant rela-off   $600 constant dynamic-off
$700 constant got-off     $800 constant strs-off
: pva ( off -- va ) elf-base + ;
got-off     pva constant lsm-slot	\ __libc_start_main ; LIBDL table = got-off pva + 8
got-off 8 + pva constant dlopen-slot
got-off 16 + pva constant dlsym-slot

0 value dynstr-len
: +str ( a u -- off ) dynstr-len >r 2dup dynstr-off r@ + str!! nip 1+ r@ + to dynstr-len r> ;
1 to dynstr-len
s" __libc_start_main" +str constant n-lsm
s" dlopen"  +str constant n-dlopen
s" dlsym"   +str constant n-dlsym
s" dlclose" +str constant n-dlclose
s" dlerror" +str constant n-dlerror
s" libc.so.6" +str constant n-libc

24 constant symsz  24 constant relasz
1 value sym#
: import ( nameoff -- )
    sym# symsz * dynsym-off + >r
    r@ w!!  $12 r@ 4 + c!!  0 r@ 6 + h!!  0 r@ 8 + x!!  0 r@ 16 + x!!  r> drop
    sym# 1- relasz * rela-off + >r
    got-off sym# 1- 8 * + pva r@ x!!  sym# 32 lshift 6 or r@ 8 + x!!  0 r> 16 + x!!
    sym# 1+ to sym# ;
0 value dyn#
: tag ( val dtag -- ) dyn# 16 * dynamic-off + >r r@ x!! r> 8 + x!! dyn# 1+ to dyn# ;

\ --- assemble the startup into the image code region (via asm.f) ---
elf-base prologue + constant code-va
code-va $80 + constant main-va
'image to 'code  0 to 'c
rbp rbp xor,  r9 rdx mov,  rsi pop,  rdx rsp mov,		\ _start (crt0)
rsp -16 #and,  rax push,  rsp push,  r8 r8 xor,  rcx rcx xor,
rdi main-va #mov,
r11 lsm-slot #mov, r11 0 [r11] mov, r11 call,  nop,		\ __libc_start_main
$80 to 'c							\ main:
rsp 8 #sub,
rdi strs-off pva #mov,  rsi 2 #mov,				\ dlopen("libtest.so", RTLD_NOW)
r11 dlopen-slot #mov, r11 0 [r11] mov, r11 call,
rbx rax mov,  rdi rbx mov,  rsi strs-off 11 + pva #mov,		\ dlsym(handle,"firth_add")
r11 dlsym-slot #mov, r11 0 [r11] mov, r11 call,
rax rax test,  22 #jz,						\ not found? skip the call, exit(0)
rdi 2 #mov,  rsi 3 #mov,  rax call,				\ firth_add(2,3) -> eax  (10+10+2 = 22 bytes)
rdi rax mov,  rax 60 #mov,  syscall,				\ sys_exit(result)  -- clean exit either way
'c constant startup-size

\ --- ELF header ---
$7f 0 c!! 69 1 c!! 76 2 c!! 70 3 c!!  2 4 c!! 1 5 c!! 1 6 c!! 0 7 c!!
2 16 h!!  62 18 h!!  1 20 w!!  code-va 24 x!!  64 32 x!!  0 40 x!!  0 48 w!!
64 52 h!!  56 54 h!!  3 56 h!!  0 58 h!!  0 60 h!!  0 62 h!!

: phdr ( type flags offset vaddr filesz memsz align idx -- )
    56 * 64 + >r
    r@ 48 + x!!  r@ 40 + x!!  r@ 32 + x!!
    dup r@ 24 + x!!  r@ 16 + x!!
    r@ 8 + x!!  r@ 4 + w!!  r> w!! ;

1 7 0 elf-base  prologue startup-size +  prologue |TARGET| +  $1000 0 phdr	\ LOAD
3 4 interp-off  interp-off  pva 28 28 1 1 phdr					\ INTERP
2 6 dynamic-off dynamic-off pva 160 160 8 2 phdr				\ DYNAMIC

s" /lib64/ld-linux-x86-64.so.2" interp-off str!!
1 hash-off w!!  6 hash-off 4 + w!!
n-lsm import  n-dlopen import  n-dlsym import  n-dlclose import  n-dlerror import
n-libc 1 tag  hash-off pva 4 tag  dynstr-off pva 5 tag  dynsym-off pva 6 tag
dynstr-len 10 tag  24 11 tag  rela-off pva 7 tag  120 8 tag  24 9 tag  0 0 tag
s" libtest.so" strs-off str!!  s" firth_add" strs-off 11 + str!!

\ --- write prologue + startup ---
s" firth" w/o bin create-file throw value firth-fd
elfhdr prologue firth-fd write-file throw
'image startup-size firth-fd write-file throw
firth-fd close-file throw
." baked ./firth ( entry=" code-va . ." startup=" startup-size . ." bytes )" cr
bye
