\ core.f

\ include constants

\ initialize all of the variables and call main
def start
    org,
    r13 'HEADER #mov,	\ need to figure out where elf loaded
    rsp RS0 [r13] mov,
    rbp DS0 [r13] mov,
    r12 'CODE [r13] mov,
    r14 'DICT [r13] mov,
    r15 'SOURCE [r13] mov,
    rdx 'MAIN [r13] mov,
    rdx rbx add,
    rdx call,

\ exit the process with status n
def exit ( n -- )	\ rax has status!
    sys_exit,

\ reset stack pointers, accept words eval loop 
def quit ( -- )
    \ reset stacks
    rsp RS0 [r13] mov,
    rbp DS0 [r13] mov,

    def refill
        \ read input
        rdx >ACCEPT [r13] mov,	\ load 'ACCEPT xt
        rdx rbx add,		\ compute absolute addr
        rdx call,               \ call 'ACCEPT
        rax 0 #cmp,
        offset quit #je,       \ if no bytes, or error quit
        offset exit #jl,       \ if no bytes, or error quit

    \ lookup words and eval loop
    def eval
        rdx >LOOKUP [r13] mov,	\ load 'LOOKUP xt
        rdx rbx add,            \ fixup address
        rdx call,               \ 

        rdx >EXECUTE [r13] mov, \ EXECUTE xt < 0
	rdx rbx add,
	rdx call,		  

        rdx >COMPILE, [r13] mov, \ COMPILE xt > 0
        rdx rbx add,
        rdx call,

        rdx >NUMBER, [r13] mov, \ LITERAL xt == 0
        rdx rbx add,            \ return 0  if quit
        rdx call,		\ return -1 if compiled
    
        rdx >ERROR [r13] mov,	\ if tos >0, throw error!
        rdx rbx add,
        rdx call,               \ error should exit / quit	
        
    \ check if end of the input buffer
    rcx >IN [r13] mov,	\ load >IN
    rdx #TIB [r13] mov,	\ load #TIB
    rcx rdx #cmp,
    offset eval #jl,	\ eval next word if >IN < #TIB
    offset refill #jmp,


\ fixes up a header entry in the data segment
def :HEADER ( n -- )
    [r13] r12 mov,
    ret

\ reads to 'TIB #TIB from STDIN, reset >IN #IN IN>
>ACCEPT :HEADER
def accept ( -- n )
    rdx rdx xor         \ clear #IN >IN IN>
    #IN [r13] rdx mov,
    >IN [r13] rdx mov,
    IN> [r13] rdx mov,
    'TIB |TIB| sys_read, \ readline to tib
    #TIB [r13] rax mov,  \ update #TIB
    ret,

\ find a word IN> #IN and return xt | 0
>LOOKUP :HEADER
def lookup (  --- xt )


\ call an xt  if negative
>EXECUTE :HEADER
def execute ( xt -- )
 
\ compile a call to an xt
>COMPILE, :HEADER
def compile, ( xt  -- )

\  Compile a numeric literal
>NUMBER, :HEADER
def number,

>ERROR :HEADER
def error


\ if >IN < $TIB
\ 	starts from >IN, skips spaces until word, 
\ 	sets IN> to start of word 
\ 	sets #IN to the length 
\ 	set >IN to character after IN> #IN +
def parse ( "name" -- )

    ret,

\ create a new dictionary entry calls parse above
def def  ( "name" -- )
    offset parse #call,     \ call parse
    [r14] r12 mov,          \ save xt in dict
    rcx #IN [r13] mov,      \ load #IN
    8 [r14] rcx mov,        \ save #IN in dict
    rdx IN> [r13] mov,      \ load IN>
    16 [r14] rdx mov,       \ save IN> in dict
    >LAST [r13] r14 mov,    \ update >LAST to point at new entry
    r14 24 add,             \ advance r14 past end
    ret, 

\ compile code
def ,code ( n -- )
    0 [r12] rax mov,
    r12 8 #add,
    rax -8 [rbp] mov,	    \ compile drop
    rbp -8 #add,
    ret,

\ compile data
def ,data ( n -- )
    0 [r13] rax mov,
    r13 8 #add,
    rax -8 [rbp] mov,	    \ compile drop
    rbp -8 #add,
    ret,

\ convert to literal
def lit, ( n -- )
    0 [rbp] rax mov,	    \ compile push
    rbp 8 #add,
    rax swap #mov,          \ compile load current tos
    ret,

   

\ set immediate
def immediate ( -- )
    rdx >LAST [r13] mov,
    rdx neg,
    >LAST [r13] rdx mov,
    ret,

\ define a constant
def constant ( n "name' -- )


\ define a variable
def value ( n "name' -- )


\ set a varaible
def to ( n "name" -- _)


def [


def ]


def :

