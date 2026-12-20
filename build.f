\ build.f
\
\ bootstrap building the image

include asm.f

\ use swiftfort dict for bootstrap constants
: const constant ;

\ maximum value consts
\ 256  const |TIB|      \ max size of TIB in bytes, redef same value
50  const |CODE|     \ code pages
25  const |DICT|     \ dictionary pages
50  const |SOURCE|   \ source pages
100 const |DATA|     \ default data pages
4096 const |PAGE|     \ page size in bytes
1    const |SCRATCH|  \ 1 page 
2    const |STACK|    \ 2 pages per stack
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

source.print
