
\ Shared ELF64 dynamic-link metadata writer, interpreted by SwiftForth in
\ elf.f and compiled by Firth for native rebuilds. All addresses here describe
\ the output ELF. Resolved process addresses are never serialized.
\ Track the temporary output metadata-page buffer.
0 value elf-page

\ Track the output ELF's mapped first-page address.
0 value elf-map

\ Track the output ELF's runtime data-header address.
0 value elf-data

\ Store a byte in the output ELF metadata page.
: elf8! ( n off -- ) elf-page + c! ;

\ Store a little-endian halfword in the output ELF metadata page.
: elf16! ( n off -- ) >r dup $ff and r@ elf8! 8 rshift r> 1+ elf8! ;

\ Store a little-endian word in the output ELF metadata page.
: elf32! ( n off -- ) >r dup $ffff and r@ elf16! 16 rshift r> 2 + elf16! ;

\ Store a cell in the output ELF metadata page.
: elf64! ( n off -- ) elf-page + ! ;

\ Copy bytes into the zeroed ELF metadata page, leaving a NUL terminator.
: elf-string ( a n off -- )
    elf-page + swap 0 do over i + c@ over i + c! loop 2drop ;

\ Write a non-load ELF program header with equal file and memory sizes.
: elf-phdr ( type flags off va size align index -- )
    56 * 64 + >r
    r@ 48 + elf64! dup r@ 40 + elf64! r@ 32 + elf64!
    dup r@ 24 + elf64! r@ 16 + elf64!
    r@ 8 + elf64! r@ 4 + elf32! r> elf32! ;

\ Write one undefined function symbol and its GLOB_DAT import relocation.
: elf-import ( name-offset index -- )
    dup 24 * 896 + >r swap r@ elf32! $12 r> 4 + elf8!
    dup 1- 24 * 1280 + >r
    dup 1- 8 * ELF-IMPORTS + elf-data + r@ elf64!
    32 lshift 6 or r> 8 + elf64! ;

\ Write one dynamic tag/value pair at its fixed output-page index.
: elf-tag ( value tag index -- )
    16 * 1408 + >r r@ elf64! r> 8 + elf64! ;

\ Construct the shared loader metadata and its four auxiliary program headers.
: elf-dynamic ( page code-va header-va -- )
    to elf-data 4096 - to elf-map to elf-page
    6 4 64 elf-map 64 + #ELF-PHDRS 56 * 8 0 elf-phdr
    3 4 768 elf-map 768 + 28 1 1 elf-phdr
    1 6 0 elf-map 4096 4096 2 elf-phdr
    2 6 1408 elf-map 1408 + 160 8 9 elf-phdr
    s" /lib64/ld-linux-x86-64.so.2" 768 elf-string
    1 832 elf32! 6 836 elf32!
    s" __libc_start_main" 1089 elf-string
    s" dlopen" 1107 elf-string
    s" dlsym" 1114 elf-string
    s" dlclose" 1120 elf-string
    s" dlerror" 1128 elf-string
    s" libc.so.6" 1136 elf-string
    1 1 elf-import 19 2 elf-import 26 3 elf-import
    32 4 elf-import 40 5 elf-import
    48 1 0 elf-tag
    elf-map 832 + 4 1 elf-tag
    elf-map 1088 + 5 2 elf-tag
    elf-map 896 + 6 3 elf-tag
    58 10 4 elf-tag 24 11 5 elf-tag
    elf-map 1280 + 7 6 elf-tag
    120 8 7 elf-tag 24 9 8 elf-tag 0 0 9 elf-tag ;
