\ core.f
\
\ Register Allocations 
\ rax - tos, arg0
\ rbx - org, resrved
\ rcx - count, arg4
\ rdx - tmp, arg3
\ rsp - return stack pointer
\ rbp - data stack pointer
\ rsi - src, arg2
\ rdi - dst, arg1
\ r8  - scratch
\ r9  - scratch
\ r10 - scratch
\ r11 - scratch
\ r12 - 'code
\ r13 - 'data
\ r14 - 'dict
\ r15 - 'source

\ Data Segment
\ LIBDL		- libdl pointer			+0
\ ARGC		- command line arugment count	+8
\ ARGV		- command line argument vector	+16
\ #DS		-- size of data stack		+24
\ SP0		-- data stack back pointer	+32
\ #RS		-- size of return stack		+40
\ RP0		-- resturn stack base poitner	+48
\ #CODE		-- size of code segment		+56
\ 'CODE		-- code segment pointer		+64
\ >CODE		-- code segement offset		+72
\ #DATA		-- size of data segment		+80
\ 'DATA		-- data segment poitner		+88
\ >DATA		-- data segement offset		+96
\ #DICT		-- size of dictionary		+104
\ 'DICT		-- dictionary segment pointer   +112
\ >DICT		-- dictionary offset		+120
\ #SOURCE	-- source segment size		+128
\ 'SOURCE	-- source segment pointer	+136
\ >SOURCE	-- source offset		+144
\ LAST		-- compiling word offest	+152
\ #TIB		-- length of input buffer	+160
\ 'TIB		-- address of input buffer      +168
\ >IN		-- offset in input buffer 	+186
\ #IN		-- length of parsed word	+174
\ IN>		-- offset of parsed word	+182
\ #LINE		-- line number			+190
\ 'LINE		-- address of line		+198
\ #SCRATCH	-- size of scratch buffer	+206
\ 'SCRATCH	-- address of scratch buffer	+214
\ user data					+222

\ reset stack pointers, accept words eval loop 
def quit ( -- )

end

\ reads to 'TIB #TIB from STDIN, reset >IN #IN IN>
def accept ( -- )

end

\ skips spaces until word, IN> start of word #IN lenght >IN after
def word ( "name" -- source len )

end

\ compile code
def ,code ( n -- )

end

\ compile data
def ,data ( n -- )

end

\ find a word
def find ( "name" --- xt )

end

\ convert to literal
def lit, ( n -- )

end

\ call an xt 
def call, ( xt -- )

end

\ set immediate
def immediate ( -- )

end

\ define a constant
def constant ( n "name' -- )

end

\ define a variable
def value ( n "name' -- )

end

\ set a varaible
def to ( n "name" -- _)

end

def [

end

def ]

end

def :

end
