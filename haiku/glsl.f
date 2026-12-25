\ GLSL expression emitter for Forth haiku.
\ Strings, the model stacks, and shader text live here. Haiku names are
\ not Forth words; the compiler in compile.f decides when these run.

\ Drop one cell. A sole top of stack is already the residue and is left there.

: drop1 ( x -- )
    depth if drop then ;

\ Drop two cells.

: drop2 ( a b -- )
    drop1 drop1 ;

\ Drop three cells.

: drop3 ( a b c -- )
    drop1 drop1 drop1 ;

\ Store a cell. The pair may be the whole stack; ! would read the guard page.

: cell! ( n a -- )
    0 -rot
    !
    drop1 ;

\ Store a byte. Same guard as cell!.

: cstore ( c a -- )
    0 -rot
    c!
    drop1 ;

\ Fill bytes. The host fill word reads the loop index instead of the byte.

variable fill-c

: byte-fill ( a n c -- )
    fill-c cell!
    dup 0= if drop2 exit then
    0 ?do
        fill-c @ over i + cstore
    loop
    drop1 ;

\ Add a cell to the value at addr.

: +cell ( n a -- )
    dup @
    rot +
    swap cell! ;

\ Store x2 at dest and x1 at the next cell. Pair order matches 2!.

: pair! ( x1 x2 dest -- )
    dup >r
    cell!
    r> cell+ cell! ;

\ Fetch a cell pair as ( x1 x2 ).

: pair@ ( a -- x1 x2 )
    dup cell+ @
    swap @ ;

\ Copy n bytes upward so a later destination does not clobber the source.

variable mv-s
variable mv-d
variable mv-n

: move> ( src dest n -- )
    mv-n cell!
    mv-d cell!
    mv-s cell!
    mv-n @
    begin
        1-
        dup 0< if drop1 exit then
        dup mv-s @ + c@
        over mv-d @ + cstore
    again ;

\ Shader text. One byte stays free for a trailing NUL.

65536 constant shmax

create shader shmax allot

variable shlen

\ Persistent copies of literals and temporary names.

65536 constant poolmax

create pool poolmax allot

variable plen

\ Model value stack. Each entry is an ( addr len ) pair.

4096 constant vcells

create vstk vcells cells allot

variable vsp

\ Model return stack. Salon >r and push share it.

1024 constant rcells

create mstk rcells cells allot

variable msp

\ Latest temporary number. Names are t0, t1, ...

variable #tmp

create tmpbuf 32 allot

variable tmpn

\ Scratch pairs so emitters do not juggle the model stack mid-string.

create sa 16 allot
create sb 16 allot
create sc 16 allot
create vt 16 allot
create vop 16 allot

\ Compile failed. Later emitters become no-ops until the next reset.

0 value haiku-bad

\ Report a compile error once and remember it. Do not abort the process.

: haiku-error ( a n -- )
    haiku-bad if drop2 exit then
    cr type cr
    1 to haiku-bad ;

\ Byte length of the shader text.

: shlen@ ( -- n )
    shlen @ ;

\ Address of the first free shader byte.

: shader-end ( -- a )
    shader shlen @ + ;

\ Append bytes. Overflow keeps the existing text and sets haiku-bad.

: g, ( a n -- )
    haiku-bad if drop2 exit then
    dup 0 <= if drop2 exit then
    dup shlen @ + shmax >= if
        drop2
        s" shader overflow" haiku-error
        exit
    then
    shader shlen @ +
    swap dup shlen +cell
    move ;

\ Newline in the shader.

create nlch 1 allot

10 nlch cstore

: nl ( -- )
    nlch 1 g, ;

\ Copy a string into the pool. The result stays valid until glsl-reset.

variable in-n
variable in-d

: intern ( a n -- a' n )
    haiku-bad if exit then
    dup 0< if drop2 0 0 s" bad string" haiku-error exit then
    dup plen @ + poolmax > if
        s" string pool overflow" haiku-error
        exit
    then
    dup in-n cell!
    pool plen @ + in-d cell!
    in-d @ swap
    move
    in-n @ plen +cell
    in-d @ in-n @ ;

\ Number of model values.

: vdepth ( -- n )
    vsp @ 2/ ;

\ Push a model value that is already resident for this compile.

: vpush-raw ( a n -- )
    haiku-bad if drop2 exit then
    vsp @ vcells 2 - > if
        drop2
        s" value stack overflow" haiku-error
        exit
    then
    vsp @ cells vstk + pair!
    2 vsp +cell ;

\ Push a model value. The text is interned.

: vpush ( a n -- )
    haiku-bad if drop2 exit then
    intern
    haiku-bad if drop2 exit then
    vpush-raw ;

\ Pop a model value. An empty stack pops the literal 0.0.

: vpop ( -- a n )
    vsp @ 0= if s" 0.0" exit then
    -2 vsp +cell
    vsp @ cells vstk + pair@ ;

\ Push a model return value.

: mpush ( a n -- )
    haiku-bad if drop2 exit then
    msp @ rcells 2 - > if
        drop2
        s" return stack overflow" haiku-error
        exit
    then
    msp @ cells mstk + pair!
    2 msp +cell ;

\ Pop a model return value. An empty stack pops 0.0.

: mpop ( -- a n )
    msp @ 0= if s" 0.0" exit then
    -2 msp +cell
    msp @ cells mstk + pair@ ;

\ Next temporary name, interned.

: newtmp ( -- a n )
    [char] t tmpbuf cstore
    #tmp @
    1 #tmp +cell
    s>d <# #s #>
    tmpbuf 1+ swap dup tmpn cell!
    move
    tmpbuf tmpn @ 1+ intern ;

\ Emit "float tN = ".

: head ( -- )
    s" float " g,
    vt pair@ g,
    s"  = " g, ;

\ Finish a declaration and push the temporary.

: tail ( -- )
    s" ;" g,
    nl
    vt pair@ vpush ;

\ Binary operator. Top of the model stack is the right operand.

: 2op ( a n -- )
    vop pair!
    vpop sb pair!
    vpop sa pair!
    newtmp vt pair!
    head
    s" (" g,
    sa pair@ g,
    s"  " g,
    vop pair@ g,
    s"  " g,
    sb pair@ g,
    s" )" g,
    tail ;

\ Comparison as 1.0 or 0.0.

: 2cmp ( a n -- )
    vop pair!
    vpop sb pair!
    vpop sa pair!
    newtmp vt pair!
    head
    s" ((" g,
    sa pair@ g,
    s"  " g,
    vop pair@ g,
    s"  " g,
    sb pair@ g,
    s" )?1.0:0.0)" g,
    tail ;

\ Logical operator on nonzero tests.

: 2logic ( a n -- )
    vop pair!
    vpop sb pair!
    vpop sa pair!
    newtmp vt pair!
    head
    s" ((" g,
    sa pair@ g,
    s"  !=0.0 " g,
    vop pair@ g,
    s"  " g,
    sb pair@ g,
    s" !=0.0)?1.0:0.0)" g,
    tail ;

\ Unary function.

: 1fn ( a n -- )
    vop pair!
    vpop sa pair!
    newtmp vt pair!
    head
    vop pair@ g,
    s" (" g,
    sa pair@ g,
    s" )" g,
    tail ;

\ Unary function of the absolute value.

: 1fnabs ( a n -- )
    vop pair!
    vpop sa pair!
    newtmp vt pair!
    head
    vop pair@ g,
    s" (abs(" g,
    sa pair@ g,
    s" ))" g,
    tail ;

\ Binary function. Top of the model stack is the second argument.

: 2fn ( a n -- )
    vop pair!
    vpop sb pair!
    vpop sa pair!
    newtmp vt pair!
    head
    vop pair@ g,
    s" (" g,
    sa pair@ g,
    s" , " g,
    sb pair@ g,
    s" )" g,
    tail ;

\ Clear shader text, pools, and both model stacks.

: glsl-reset ( -- )
    0 shlen cell!
    0 vsp cell!
    0 msp cell!
    0 plen cell!
    0 #tmp cell! ;

\ Shader text address and length.

: shader@ ( -- a n )
    shader shlen @ ;

\ NUL-terminate the shader and return its address.

: shaderz ( -- a )
    0 shader-end cstore
    shader ;

