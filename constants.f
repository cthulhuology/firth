\ constants.f

\ offsets into data segment for system variables
0  constant LIBDL       \ libdl pointer
8  constant ARGC        \ command line arugment count
16 constant ARGV        \ command line argument vector
24 constant #DS         \ size of data stack
32 constant SP0         \ data stack back pointer
40 constant #RS         \ size of return stack
48 constant RP0         \ resturn stack base poitner
56 constant #CODE       \ size of code segment
64 constant 'CODE       \ code segment pointer
72 constant >CODE       \ code segement offset
80 constant #DATA       \ size of data segment
88 constant 'DATA       \ data segment poitner
96 constant >DATA       \ data segement offset
104 constant #DICT      \ size of dictionary
112 constant 'DICT      \ dictionary segment pointer
120 constant >DICT      \ dictionary offset
128 constant #SOURCE    \ source segment size
136 constant 'SOURCE    \ source segment pointer
144 constant >SOURCE    \ source offset
152 constant >LAST      \ compiling word offest
160 constant #TIB       \ length of input buffer
168 constant 'TIB       \ address of input buffer
176 constant >IN        \ offset in input buffer
184 constant #IN        \ length of parsed word
192 constant IN>        \ offset of parsed word
200 constant #LINE      \ line number
208 constant 'LINE      \ address of line
216 constant #SCRATCH   \ size of scratch buffer
224 constant 'SCRATCH   \ address of scratch buffer
232 constant 'MAIN      \ xt to execute on start
240 constant >ACCEPT    \ xt to read new data
248 constant >LOOKUP    \ xt to find a word in dict
256 constant >NUMBER,   \ xt to convert a wrod to a number
264 constant >COMPILE,  \ xt to compile an xt
272 constant >EXECUTE,  \ xt to excute an xt
280 constant >ERROR     \ xt to compile a quit

\ maximum value constants
256  constant |TIB|      \ max size of TIB in bytes
500  constant |CODE|     \ code pages
250  constant |DICT|     \ dictionary pages
500  constant |SOURCE|   \ source pages
1000 constant |DATA|     \ default data pages
4096 constant |PAGE|     \ page size in bytes
1    constant |SCRATCH|  \ 1 page 
2    constant |STACK|    \ 2 pages per stack
1    constant |GUARD|    \ 1 page per guard

