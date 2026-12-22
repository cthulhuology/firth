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

\ maximum value consts
256  const |TIB|      \ max size of TIB in bytes
500  const |CODE|     \ code pages
250  const |DICT|     \ dictionary pages
500  const |SOURCE|   \ source pages
1000 const |DATA|     \ default data pages
4096 const |PAGE|     \ page size in bytes
1    const |SCRATCH|  \ 1 page 
2    const |STACK|    \ 2 pages per stack
1    const |GUARD|    \ 1 page per guard

