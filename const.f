\ constants.f

\ offsets into data segment for system variables
0   const LIBDL      \ libdl pointer
8   const ARGC       \ command line arugment count
16  const ARGV       \ command line argument vector
24  const #DS        \ size of data stack
32  const SP0        \ data stack back pointer
40  const #RS        \ size of return stack
48  const RP0        \ resturn stack base poitner
56  const #CODE      \ size of code segment
64  const 'CODE      \ code segment pointer
72  const >CODE      \ code segement offset
80  const #DATA      \ size of data segment
88  const 'DATA      \ data segment poitner
96  const >DATA      \ data segement offset
104 const #DICT      \ size of dictionary
112 const 'DICT      \ dictionary segment pointer
120 const >DICT      \ dictionary offset
128 const #SOURCE    \ source segment size
136 const 'SOURCE    \ source segment pointer
144 const >SOURCE    \ source offset
152 const >LAST      \ compiling word offest
160 const #TIB       \ length of input buffer
168 const 'TIB       \ address of input buffer
176 const >IN        \ offset in input buffer
184 const #IN        \ length of parsed word
192 const IN>        \ offset of parsed word
200 const #LINE      \ line number
208 const 'LINE      \ address of line
216 const #SCRATCH   \ size of scratch buffer
224 const 'SCRATCH   \ address of scratch buffer
232 const >SCRATCH   \ offset into scratch
240 const 'MAIN      \ xt to execute on start
248 const >ACCEPT    \ xt to read new data
256 const >LOOKUP    \ xt to find a word in dict
264 const >NUMBER,   \ xt to convert a wrod to a number
272 const >COMPILE,  \ xt to compile an xt
280 const >EXECUTE   \ xt to execute an xt
288 const >ERROR     \ xt to compile a quit
296 const >CALL      \ code cursor just past the last compiled call (; tail-call)
304 const DS0       \ data-stack start (rbp; grows up)   -- populated at startup
312 const RS0       \ return-stack start (rsp; grows down) -- populated at startup

\ Pending hook table (six cells, applied at an input boundary).
320 const PENDING-HOOKS

\ maximum value consts  (segment sizes match bootstrap.f; no real segment < 2MB)
256  const |TIB|      \ max size of TIB in bytes
2560 const |CODE|     \ code pages       (10 MB)
512  const |DICT|     \ dictionary pages (2 MB)
2560 const |SOURCE|   \ source pages     (10 MB)
5120 const |DATA|     \ data pages      (20 MB; data dwarfs code in real programs)
4096 const |PAGE|     \ page size in bytes
1    const |SCRATCH|  \ 1 page
512  const |STACK|    \ pages per stack  (2 MB)
1    const |GUARD|    \ 1 page per guard

\ byte offset from the code-segment base to the header (data segment): code + dict
\ + source + 3 stacks + 4 guards, in pages.  start computes r13 = rbx + |HDROFF|.
|CODE| |DICT| + |SOURCE| + |STACK| 3 * + |GUARD| 4 * + |PAGE| * const |HDROFF|


\ Self-build source length is persistent; builder workspace starts at 512 and
\ is reconstructed at runtime rather than copied into a saved image.
448 const #BUILD-SOURCE
512 const BUILD-CODE
520 const BUILD-DICT
528 const BUILD-END
608 const FIND-NAME
616 const FIND-LENGTH
632 const OUTPUT-HEADER
640 const OUTPUT-FD
648 const OUTPUT-OFFSET
656 const OUTPUT-INDEX
664 const BUILD-OUTPUT
672 const COLON-OPEN
