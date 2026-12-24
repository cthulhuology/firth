
\ const.f
\ offsets into data segment for system variables
\ Locate the runtime pointer to the four resolved dlopen/dlsym/dlclose/dlerror slots.
0   const LIBDL      \ libdl pointer

\ Reserve five loader-written import cells, starting with __libc_start_main.
1024 const ELF-IMPORTS

\ Count the shared ELF writer's program headers, including loader metadata.
10 const #ELF-PHDRS

\ Command line argument count
8   const ARGC       \ command line arugment count

\ Command line argument vector
16  const ARGV       \ command line argument vector

\ Size of data stack
24  const #DS        \ size of data stack

\ Data stack back pointer
32  const SP0        \ data stack back pointer

\ Size of return stack
40  const #RS        \ size of return stack

\ Return stack base pointer
48  const RP0        \ resturn stack base poitner

\ Size of code segment
56  const #CODE      \ size of code segment

\ Code segment pointer
64  const 'CODE      \ code segment pointer

\ Code segment offset
72  const >CODE      \ code segement offset

\ Size of data segment
80  const #DATA      \ size of data segment

\ Data segment pointer
88  const 'DATA      \ data segment poitner

\ Data segment offset
96  const >DATA      \ data segement offset

\ Size of dictionary
104 const #DICT      \ size of dictionary

\ Dictionary segment pointer
112 const 'DICT      \ dictionary segment pointer

\ Dictionary offset
120 const >DICT      \ dictionary offset

\ Source segment size
128 const #SOURCE    \ source segment size

\ Source segment pointer
136 const 'SOURCE    \ source segment pointer

\ Source offset
144 const >SOURCE    \ source offset

\ Compiling word offset
152 const >LAST      \ compiling word offest

\ Length of input buffer
160 const #TIB       \ length of input buffer

\ Address of input buffer
168 const 'TIB       \ address of input buffer

\ Offset in input buffer
176 const >IN        \ offset in input buffer

\ Length of parsed word
184 const #IN        \ length of parsed word

\ Offset of parsed word
192 const IN>        \ offset of parsed word

\ Line number
200 const #LINE      \ line number

\ Address of line
208 const 'LINE      \ address of line

\ Size of scratch buffer
216 const #SCRATCH   \ size of scratch buffer

\ Address of scratch buffer
224 const 'SCRATCH   \ address of scratch buffer

\ Offset into scratch
232 const >SCRATCH   \ offset into scratch

\ Xt to execute on start
240 const 'MAIN      \ xt to execute on start

\ Xt to read new data
248 const >ACCEPT    \ xt to read new data

\ Xt to find a word in dict
256 const >LOOKUP    \ xt to find a word in dict

\ Xt to convert a word to a number
264 const >NUMBER,   \ xt to convert a wrod to a number

\ Xt to compile an xt
272 const >COMPILE,  \ xt to compile an xt

\ Xt to execute an xt
280 const >EXECUTE   \ xt to execute an xt

\ Xt to compile a quit
288 const >ERROR     \ xt to compile a quit

\ Code cursor just past the last compiled call (; tail-call)
296 const >CALL      \ code cursor just past the last compiled call (; tail-call)

\ Data-stack start (rbp; grows up)   -- populated at startup
304 const DS0       \ data-stack start (rbp; grows up)   -- populated at startup

\ Return-stack start (rsp; grows down) -- populated at startup
312 const RS0       \ return-stack start (rsp; grows down) -- populated at startup

\ Pending hook table (six cells, applied at an input boundary).
320 const PENDING-HOOKS

\ maximum value consts  (segment sizes match bootstrap.f; no real segment < 2MB)
256  const |TIB|      \ max size of TIB in bytes

\ Code pages       (10 MB)
2560 const |CODE|     \ code pages       (10 MB)

\ Dictionary pages (2 MB)
512  const |DICT|     \ dictionary pages (2 MB)

\ Source pages     (10 MB)
2560 const |SOURCE|   \ source pages     (10 MB)

\ Data pages      (20 MB; data dwarfs code in real programs)
5120 const |DATA|     \ data pages      (20 MB; data dwarfs code in real programs)

\ Page size in bytes
4096 const |PAGE|     \ page size in bytes

\ 1 page
1    const |SCRATCH|  \ 1 page

\ Pages per stack  (2 MB)
512  const |STACK|    \ pages per stack  (2 MB)

\ 1 page per guard
1    const |GUARD|    \ 1 page per guard

\ byte offset from the code-segment base to the header (data segment): code + dict
\ + source + 3 stacks + 4 guards, in pages.  start computes r13 = rbx + |HDROFF|.
|CODE| |DICT| + |SOURCE| + |STACK| 3 * + |GUARD| 4 * + |PAGE| * const |HDROFF|

\ Self-build source length is persistent; builder workspace starts at 512 and
\ is reconstructed at runtime rather than copied into a saved image.
448 const #BUILD-SOURCE

\ Locate the new-image origin field.
512 const BUILD-CODE

\ Locate the new dictionary frontier field.
520 const BUILD-DICT

\ Locate the emitted code-end field.
528 const BUILD-END

\ Locate the rebuild dictionary search-name workspace.
608 const FIND-NAME

\ Locate the rebuild dictionary search-length workspace.
616 const FIND-LENGTH

\ Locate the temporary output-header pointer.
632 const OUTPUT-HEADER

\ Locate the image output descriptor field.
640 const OUTPUT-FD

\ Locate the output-file cursor field.
648 const OUTPUT-OFFSET

\ Locate the program-header index field.
656 const OUTPUT-INDEX

\ Locate the destination-path pointer field.
664 const BUILD-OUTPUT

\ Track the immutable dictionary frontier before CLI input adds definitions.
672 const IMAGE-DICT

\ Track a separately staged canonical source package for native extensions.
680 const STAGED-SOURCE

\ Track the staged source package's byte length, including build-finish.
688 const STAGED-LENGTH

\ Link data-relative ranges that must be zero in saved executables.
696 const VOLATILE-DATA

\ Select live snapshot serialization rather than a clean source rebuild.
704 const SNAPSHOT
