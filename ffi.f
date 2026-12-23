
\ ffi.f
\
\ C FFI via the System V AMD64 ABI.  integer/pointer args go in rdi rsi rdx rcx
\ r8 r9 (note rcx for arg4, unlike the syscall ABI's r10); the result comes back
\ in rax.  float/double args go in xmm0-7 and float results in xmm0 -- not done
\ yet (see todo).  the C stack is rsp, shared with the forth return stack, so we
\ 16-align rsp for the call and restore it afterward.  the callee preserves
\ rbx/rbp/r12-r15 (our reserved registers), so forth state survives the call.
\
\ calling convention (like sys6): push the args in C order (arg1 first), pad up
\ to 6 cells, then the function address last (= tos).  c6 loads the six cells
\ into the arg registers, calls, and leaves the result.  e.g. a 2-arg call
\ foo(a,b):  ( a b 0 0 0 0 &foo ) c6.
\
\ todo (to run ~/forth/raylib.f/*):
\   - `library` ( dlopen the .so, remember the handle ) and `function:` ( parse
\     the ( i u a %f d ... ) signature, dlsym the symbol, generate the marshal );
\   - xmm/float + double args/results (System V xmm0-7; variadic needs al=#xmm),
\     which needs a little SSE in asm.f (xmm regs, movq / movsd);
\   - struct args/returns by value (Vector2, Color, ... ; the reference ffi.f
\     classifies these into INTEGER/SSE/MEMORY eightbytes).
\ c6 ( a1 a2 a3 a4 a5 a6 fn -- result ) : System V call, 6 integer/pointer args
: c6
    0 [rbp] rsp mov,		\ save rsp at the free data cell (C never touches rbp's region)
    r11 rax mov,		\ r11 = fn (tos)
    rdi -48 [rbp] mov,		\ arg1
    rsi -40 [rbp] mov,		\ arg2
    rdx -32 [rbp] mov,		\ arg3
    rcx -24 [rbp] mov,		\ arg4   (System V: rcx)
    r8  -16 [rbp] mov,		\ arg5
    r9   -8 [rbp] mov,		\ arg6
    rsp -16 #and,		\ 16-align rsp for the call
    r11 call,			\ call the C function
    rsp 0 [rbp] mov,		\ restore rsp
    rbp -48 #add,		\ drop the 6 arg cells; result (rax) is tos
    ret, ;

\ --- dynamic loader (libdl) ---
\ LIBDL (const.f) points at a 4-entry table of resolved addresses filled by the
\ elf/startup:  [0]=dlopen [1]=dlsym [2]=dlclose [3]=dlerror .  each word below
\ marshals its args System V style, 16-aligns rsp, calls, and leaves the result.
\ dlopen ( path flags -- handle )
: dlopen
    rsi rax mov,		\ flags (tos) -> rsi (arg2)
    rdi -8 [rbp] mov,		\ path (nos)  -> rdi (arg1)
    r11 LIBDL [r13] mov, r11 0 [r11] mov,	\ r11 = dlopen
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    rbp -8 #add,		\ drop path; handle (rax) is tos
    ret, ;

\ dlsym ( handle symbol -- addr )
: dlsym
    rsi rax mov,		\ symbol -> rsi
    rdi -8 [rbp] mov,		\ handle -> rdi
    r11 LIBDL [r13] mov, r11 8 [r11] mov,	\ r11 = dlsym
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    rbp -8 #add,		\ drop handle; addr (rax) is tos
    ret, ;

\ dlclose ( handle -- status )
: dlclose
    rdi rax mov,		\ handle -> rdi
    r11 LIBDL [r13] mov, r11 16 [r11] mov,	\ r11 = dlclose
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    ret, ; 			\ status (rax) is tos

\ dlerror ( -- msg )
: dlerror
    r11 LIBDL [r13] mov, r11 24 [r11] mov,	\ r11 = dlerror
    0 [rbp] rax mov, rbp 8 #add,		\ push: make room (save old tos)
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    ret, ; 			\ msg (rax) is tos

\ ====================================================================
\ stage 1 -- System V eightbyte classifier + per-argument records
\ (ported from ~/forth/ffi.f/ffi.f; Linux only, no abort, no letter-field
\ structs -- the raylib binding uses only {N} and {%N}).
\ ====================================================================
\ Set the true constant.
-1 constant true

 \ Set the false constant.
 0 constant false

\ eightbyte classes
0 constant cl_none

\ Set the cl_integer constant.
1 constant cl_integer

\ Set the cl_sse constant.
2 constant cl_sse

\ Set the cl_memory constant.
3 constant cl_memory

\ Set the max-ffi constant.
32 constant max-ffi

\ argument / return kinds
0 constant arg_none

\ Set the arg_int constant.
1 constant arg_int

\ Set the arg_float constant.
2 constant arg_float

\ Set the arg_double constant.
3 constant arg_double

\ Set the arg_struct constant.
4 constant arg_struct

\ Set the ret_none constant.
0 constant ret_none

\ Set the ret_int constant.
1 constant ret_int

\ Set the ret_float constant.
2 constant ret_float

\ Set the ret_double constant.
3 constant ret_double

\ Set the ret_struct constant.
4 constant ret_struct

\ Two-cell integer return (rax:rdx)
5 constant ret_dint		\ two-cell integer return (rax:rdx)

\ --- classifier / assignment state ---
\ Argument count
variable #args			\ argument count

\ Data-stack argument count
variable #dargs			\ data-stack argument count

\ Return kind count (0/1)
variable #ret			\ return kind count (0/1)

\ Sret: a hidden result pointer in the first int reg
variable hidden-ret		\ sret: a hidden result pointer in the first int reg

\ Bytes of MEMORY/overflow args on the C stack
variable stack-bytes		\ bytes of MEMORY/overflow args on the C stack

\ Reserve storage for ret-size.
variable ret-size

\ Reserve storage for ret-n8.
variable ret-n8

\ Reserve storage for ret-mem.
variable ret-mem

\ Next integer arg register (0..5)
variable ireg#			\ next integer arg register (0..5)

\ Next xmm arg register (0..7)
variable freg#			\ next xmm arg register (0..7)

\ Next C-stack offset for overflow args
variable soff#			\ next C-stack offset for overflow args

\ Struct-is-MEMORY flag (reference's MEM?; renamed, asm.f has mem?)
variable mem-flag		\ struct-is-MEMORY flag (reference's MEM?; renamed, asm.f has mem?)

\ Running struct size during classification
variable sz			\ running struct size during classification

\ Return eightbyte classes [0],[1]
create   ret-cl  2 allot	\ return eightbyte classes [0],[1]

\ Scratch eightbyte classes during classification
create   eb-cl   2 allot	\ scratch eightbyte classes during classification

\ --- per-argument records (parallel arrays, indexed by arg number) ---
\ 1 byte: arg kind
create a-kind  max-ffi allot		\ 1 byte: arg kind

\ Cell: byte size
create a-size  max-ffi cells allot	\ cell: byte size

\ 1 byte: number of eightbytes
create a-n8    max-ffi allot		\ 1 byte: number of eightbytes

\ 2 bytes: eightbyte classes
create a-cl    max-ffi 2 * allot	\ 2 bytes: eightbyte classes

\ 1 byte: MEMORY-class flag
create a-mem   max-ffi allot		\ 1 byte: MEMORY-class flag

\ 1 byte: 0 = in registers, 1 = on the stack
create a-pass  max-ffi allot		\ 1 byte: 0 = in registers, 1 = on the stack

\ 1 byte: register index for eightbyte 0
create a-r0    max-ffi allot		\ 1 byte: register index for eightbyte 0

\ 1 byte: register index for eightbyte 1
create a-r1    max-ffi allot		\ 1 byte: register index for eightbyte 1

\ Cell: C-stack offset (when passed on the stack)
create a-soff  max-ffi cells allot	\ cell: C-stack offset (when passed on the stack)

\ Cell: data-stack slot of the argument
create a-dslot max-ffi cells allot	\ cell: data-stack slot of the argument

\ --- helpers ---
\ Round a byte count up to the supplied alignment.
: align-up ( n align -- n' )
    dup 0= if drop exit then
    1- tuck + swap invert and ;

\ Round a byte count up to an eightbyte boundary.
: round8 ( n -- n' )  7 + -8 and ;

\ merge two eightbyte classes per the System V rules
: merge-class ( c1 c2 -- c )
    2dup = if drop exit then
    dup cl_none = if drop exit then
    over cl_none = if nip exit then
    dup cl_memory = if nip exit then
    over cl_memory = if drop exit then
    dup cl_integer = if nip exit then
    over cl_integer = if drop exit then
    2drop cl_sse ;

\ fold a field's class into the eightbyte at the given byte offset
: class-eb ( offset class -- )
    swap 8 / dup 2 >= if 2drop true mem-flag ! exit then
    dup eb-cl + c@ rot merge-class swap eb-cl + c! ;

\ finish an aggregate: size>16 -> MEMORY, else classify by eb-cl
: finish-agg ( -- size n8 c0 c1 mem )
    sz @ 16 > if true mem-flag ! then
    mem-flag @ if
        sz @  0  cl_memory cl_memory true
    else
        sz @  dup 7 + 8 /  eb-cl c@  eb-cl 1+ c@  false
    then ;

\ Test whether every aggregate eightbyte uses the SSE class.
: all-sse ( size -- size n8 c0 c1 mem )
    dup sz !  false mem-flag !  cl_none eb-cl c!  cl_none eb-cl 1+ c!
    dup 16 > if drop finish-agg exit then
    0 cl_sse class-eb
    dup 8 > if 8 cl_sse class-eb then
    drop finish-agg ;

\ Test whether every aggregate eightbyte uses the integer class.
: all-integer ( size -- size n8 c0 c1 mem )
    dup sz !  false mem-flag !  cl_none eb-cl c!  cl_none eb-cl 1+ c!
    dup 16 > if drop finish-agg exit then
    0 cl_integer class-eb
    dup 8 > if 8 cl_integer class-eb then
    drop finish-agg ;

\ strip the { } braces off a struct token
: strip-braces ( addr u -- addr' u' )  1 /string 1- ;

\ parse a struct specifier body (braces already stripped):
\   %N / %%N -> all-SSE (float / double vector) ; N -> all-INTEGER
: parse-spec ( addr u -- size n8 c0 c1 mem )
    over c@ [char] % = if
        1 /string
        over c@ [char] % = if 1 /string then	\ %%N doubles: same SSE handling
        number? drop all-sse exit
    then
    number? drop all-integer ;

\ --- eightbyte queries over a stored argument record ---
\ Fetch an aggregate argument's eightbyte classification.
: eb-class ( i eb -- class )  swap 2 * + a-cl + c@ ;

\ Calculate the remaining byte length of an aggregate eightbyte.
: eb-len   ( i eb -- n )  swap cells a-size + @ swap 8 * - 0 max 8 min ;

\ Count the integer-class eightbytes in an aggregate.
: n8-ints ( i -- n )
    0 swap dup a-n8 + c@ 0 do
        dup i eb-class cl_integer = if swap 1+ swap then
    loop drop ;

\ Count the SSE-class eightbytes in an aggregate.
: n8-sses ( i -- n )
    0 swap dup a-n8 + c@ 0 do
        dup i eb-class cl_sse = if swap 1+ swap then
    loop drop ;

\ --- store a classified aggregate into the arg / return records ---
\ Save a classified aggregate's argument metadata.
: store-arg-agg ( size n8 c0 c1 mem i -- )
    >r
    r@ a-mem + c!			\ mem
    r@ 2 * a-cl + 1+ c!			\ c1
    r@ 2 * a-cl + c!			\ c0
    r@ a-n8 + c!			\ n8
    r> cells a-size + ! ; 		\ size

\ Save a classified aggregate's return metadata.
: store-ret-agg ( size n8 c0 c1 mem -- )
    ret-mem !  ret-cl 1+ c!  ret-cl c!  ret-n8 !  ret-size ! ;

\ reset all records + counters for a fresh FUNCTION:
: ffi-erase ( -- )
    0 #args !  0 #dargs !  0 hidden-ret !  0 stack-bytes !
    0 ret-size !  0 ret-n8 !  0 ret-mem !  0 ret-cl c!  0 ret-cl 1+ c!
    a-kind  max-ffi erase
    a-size  max-ffi cells erase
    a-n8    max-ffi erase
    a-cl    max-ffi 2 * erase
    a-mem   max-ffi erase
    a-pass  max-ffi erase
    a-r0    max-ffi erase
    a-r1    max-ffi erase
    a-soff  max-ffi cells erase
    a-dslot max-ffi cells erase
    0 ireg# !  0 freg# !  0 soff# ! ;

\ ====================================================================
\ stage 2 -- signature parser.  walks the ( i u a %f %%d {N} {%N} -- ... )
\ stack comment, classifies each token, and fills the a-* records.
\ ====================================================================
\ is this kind a floating arg (lives on the x87 fp stack, goes to xmm) ?
: fp-kind? ( k -- flag )  dup arg_float = swap arg_double = or ;

\ classify + store a struct argument / return (braces still on)
: parse-struct-arg ( addr u -- )
    strip-braces parse-spec		\ ( size n8 c0 c1 mem )
    #args @ store-arg-agg		\ store into record #args
    1 #dargs +! ; 			\ a struct is passed by pointer -> a data arg

\ Parse an aggregate return type into its classification record.
: parse-struct-ret ( addr u -- )
    strip-braces parse-spec store-ret-agg ;

\ parse one argument token -> its kind (arg_none at the "--" separator).
\ %f -> arg_float, %%d -> arg_double (arg_float - (2nd char == %)); { -> struct.
: (arg) ( -- kind )
    token
    2dup s" --" compare 0= if 2drop arg_none exit then
    over c@ [char] { = if parse-struct-arg arg_struct exit then
    over c@ [char] % = if
        over 1+ c@ [char] % = >r 2drop arg_float r> - exit
    then
    2drop 1 #dargs +! arg_int ; 		\ i / u / a / *a : an integer/pointer data arg

\ parse the return token -> its kind (ret_none at the closing ")")
: (ret) ( -- kind )
    token
    2dup s" )" compare 0= if 2drop ret_none exit then
    over c@ [char] { = if parse-struct-ret ret_struct exit then
    over c@ [char] % = if
        over 1+ c@ [char] % = >r 2drop ret_float r> - exit
    then
    2drop ret_int ;

\ record an argument kind: store it, set its scalar size, bump #args
\ (struct sizes were already stored by parse-struct-arg).
: +arg ( kind -- )
    #args @ >r
    dup r@ a-kind + c!
    dup arg_struct <> if
        arg_float = if 4 else 8 then
        r@ cells a-size + !
    else drop then
    r> drop  1 #args +! ;

\ One return value: store its kind
: +ret ( kind -- )  #ret ! ; 		\ one return value: store its kind

\ assign each arg its data-stack slot: non-fp args consume cells (highest slot
\ first = #dargs-1, counting down); fp args get -1 (they are on the fp stack).
: fill-dslots ( -- )
    #dargs @ 1-  0			\ ( slot i )
    begin dup #args @ < while
        dup a-kind + c@ fp-kind? if
            -1 over cells a-dslot + !
        else
            2dup cells a-dslot + !  swap 1- swap
        then
        1+
    repeat 2drop ;

\ analyze the whole signature (>IN is already past the function name).
: (parse-args) ( -- )
    ffi-erase  0 #ret !
    token 2drop				\ consume the opening "("
    begin (arg) ?dup while +arg repeat
    begin (ret) ?dup while +ret repeat
    fill-dslots ;

\ ====================================================================
\ stage 3 -- register / stack assignment (System V, Linux).  fills a-pass
\ (0=reg 1=stack), a-r0/a-r1 (reg indices), a-soff (stack offset), and
\ stack-bytes.  integer args/eightbytes -> rdi rsi rdx rcx r8 r9 (indices
\ 0..5); sse -> xmm0..7; overflow / MEMORY structs -> the C stack.
\ ====================================================================
\ pass argument i on the C stack: record offset, advance soff# (8-aligned)
: >stack ( i -- )
    1 over a-pass + c!
    soff# @ over cells a-soff + !
    cells a-size + @ round8 soff# +! ;

\ does arg i's struct fit in the remaining int + sse registers?
: struct-fits ( i -- flag )
    dup n8-ints ireg# @ + 6 > if drop false exit then
    n8-sses freg# @ + 8 > 0= ;

\ store register index r into a-r0[i] (eb 0) or a-r1[i] (eb 1)
: arg-r! ( i eb r -- )  -rot if a-r1 else a-r0 then + c! ;

\ Assign an integer argument to a register or stack slot.
: assign-int ( i -- )
    ireg# @ 6 < if
        0 over a-pass + c!
        ireg# @ swap a-r0 + c!
        1 ireg# +!
    else >stack then ;

\ Assign a floating argument to an XMM register or stack slot.
: assign-fp ( i -- )
    freg# @ 8 < if
        0 over a-pass + c!
        freg# @ swap a-r0 + c!
        1 freg# +!
    else >stack then ;

\ assign a ≤16-byte struct's eightbytes to the next int / sse registers
: assign-struct-regs ( i -- )
    0 over a-pass + c!
    dup a-n8 + c@ 0 do
        dup i eb-class cl_integer = if
            dup i ireg# @ arg-r!  1 ireg# +!
        else
            dup i freg# @ arg-r!  1 freg# +!
        then
    loop drop ;

\ Assign an aggregate argument according to its eightbyte classes.
: assign-struct ( i -- )
    dup a-mem + c@ if >stack exit then		\ MEMORY class -> stack
    dup struct-fits 0= if >stack exit then	\ not enough registers -> stack
    assign-struct-regs ;

\ Assign argument locations for the C call.
: assign ( -- )
    0 ireg# !  0 freg# !  0 soff# !  0 hidden-ret !
    ret-mem @ if -1 hidden-ret !  1 ireg# ! then	\ sret: hidden pointer in rdi
    0					\ ( i )
    begin dup #args @ < while
        dup a-kind + c@ case
            arg_int    of dup assign-int    endof
            arg_float  of dup assign-fp     endof
            arg_double of dup assign-fp     endof
            arg_struct of dup assign-struct endof
        endcase
        1+
    repeat drop
    soff# @ 15 + -16 and stack-bytes ! ; 	\ 16-align the C-stack arg area

\ ====================================================================
\ stage 4a -- wrapper code generator (Firth model: tos in rax, rbp grows up).
\ the emitted prologue spills tos to [rbp] so arg slot s lives at [rbp - 8*s];
\ rsp is saved at [rbp+8]; x87<->xmm staging uses [rbp+16].  these words run at
\ function: time and EMIT the wrapper body.
\ ====================================================================
\ move rax into the n-th integer ABI register (rdi rsi rdx rcx r8 r9)
: rax>ireg ( n -- )
    case
        0 of rdi rax mov, endof   1 of rsi rax mov, endof
        2 of rdx rax mov, endof   3 of rcx rax mov, endof
        4 of r8  rax mov, endof   5 of r9  rax mov, endof
    endcase ;

\ emit a load of data-stack slot s into rax / r10 : [rbp - 8*s]
: rbp>rax ( s -- )  rax swap 8 * negate [rbp] mov, ;

\ Copy the Firth data-stack pointer to the argument-loading register.
: rbp>r10 ( s -- )  r10 swap 8 * negate [rbp] mov, ;

\ read the register assigned to arg i's eightbyte eb
: arg-r@ ( i eb -- r )  if a-r1 else a-r0 then + c@ ;

\ emit a sized load from [r10+off] into rax (zero-extended)
: load-i-r10 ( off len -- )
    case
        8 of rax swap [r10] mov,    endof
        4 of rax swap [r10] movl,   endof
        2 of rax swap [r10] movzxw, endof
        1 of rax swap [r10] movb, movzxb, endof
    endcase ;

\ emit a sized store of rax to [r11+off]  (struct returns)
: store-i-r11 ( off len -- )
    case
        8 of [r11] rax mov,  endof
        4 of [r11] rax movl, endof
        2 of [r11] rax movw, endof
        1 of [r11] rax movb, endof
    endcase ;

\ --- place arguments that go on the C stack ---
\ Rep movsb  size bytes  [ptr] -> [rsp+soff]
: copy-struct-stack ( i -- )		\ rep movsb  size bytes  [ptr] -> [rsp+soff]
    dup cells a-dslot + @ rsi swap 8 * negate [rbp] mov,	\ rsi = struct ptr
    dup cells a-soff  + @ rdi swap [rsp] lea,		\ rdi = rsp + soff
    cells a-size + @ rcx swap #mov,			\ rcx = size
    cld, repe, movsb, ;

\ Integer scalar -> [rsp+soff]
: store-int-stack ( i -- )		\ integer scalar -> [rsp+soff]
    dup cells a-dslot + @ rbp>rax
    cells a-soff + @ [rsp] rax mov, ;

\ Copy stack-assigned arguments into the C call frame.
: place-stack-args ( -- )
    0 begin dup #args @ < while
        dup a-pass + c@ if
            dup a-kind + c@ dup arg_struct = if
                drop dup copy-struct-stack
            else fp-kind? 0= if dup store-int-stack then then
        then
        1+
    repeat drop ;

\ --- load integer registers (int scalars + struct integer eightbytes) ---
\ Load an integer argument or aggregate eightbyte into a C register.
: load-int-arg ( i -- )
    dup a-kind + c@ arg_struct = if
        dup cells a-dslot + @ rbp>r10		\ r10 = struct ptr
        dup a-n8 + c@ 0 do
            dup i eb-class cl_integer = if
                i 8 * over i eb-len load-i-r10
                dup i arg-r@ rax>ireg
            then
        loop drop
    else
        dup cells a-dslot + @ rbp>rax
        a-r0 + c@ rax>ireg
    then ;

\ Load all integer argument registers for the C call.
: load-iregs ( -- )
    0 begin dup #args @ < while
        dup a-pass + c@ 0= if
            dup a-kind + c@ dup arg_int = swap arg_struct = or if
                dup load-int-arg
            then
        then
        1+
    repeat drop ;

\ --- load float registers ---
\ scalar fp: pop x87 ST0 to [rbp+16], then movss/movsd to xmm[a-r0] or [rsp+soff]
: load-scalar-fp ( i -- )
    dup a-kind + c@ arg_double = if
        16 [rbp] fstp-d,
        dup a-pass + c@ if
            rax 16 [rbp] mov,  cells a-soff + @ [rsp] rax mov,
        else  a-r0 + c@ 16 [rbp] movsd,  then
    else
        16 [rbp] fstp-s,
        dup a-pass + c@ if
            rax 16 [rbp] movl,  cells a-soff + @ [rsp] rax movl,
        else  a-r0 + c@ 16 [rbp] movss,  then
    then ;

\ struct SSE eightbytes -> xmm (movsd for an 8-byte eightbyte, movss for 4)
: load-struct-sse ( i -- )
    dup cells a-dslot + @ rbp>r10
    dup a-n8 + c@ 0 do
        dup i eb-class cl_sse = if
            dup i eb-len 4 > if
                dup i arg-r@ i 8 * [r10] movsd,
            else
                dup i arg-r@ i 8 * [r10] movss,
            then
        then
    loop drop ;

\ Load all floating argument registers for the C call.
: load-fregs ( -- )
    0 begin dup #args @ < while			\ scalar fp args, REVERSE order (x87 pops ST0)
        #args @ 1- over -
        dup a-kind + c@ fp-kind? if load-scalar-fp else drop then
        1+
    repeat drop
    0 begin dup #args @ < while			\ struct SSE eightbytes
        dup a-kind + c@ arg_struct =  over a-pass + c@ 0= and if
            dup load-struct-sse
        then
        1+
    repeat drop ;

\ sret: load the hidden destination pointer (slot #dargs) into rdi
: load-hidden ( -- )
    hidden-ret @ if  rdi #dargs @ 8 * negate [rbp] mov,  then ;

\ --- returns ---
\ drop the #dargs consumed arg cells, leaving the cell below them as tos (void/fp)
: drop-dargs ( -- )
    #dargs @ 8 * negate
    rax over [rbp] mov,  rbp swap #add, ;

\ integer return: the C value is already in rax; just drop args in place
: result-int ( -- )  #dargs @ 1- 8 * negate rbp swap #add, ;

\ Move a C single-precision result onto the Firth float stack.
: result-float  ( -- )  16 [rbp] xmm0 movss,  16 [rbp] fld-s,  drop-dargs ;

\ Move a C double-precision result onto the Firth float stack.
: result-double ( -- )  16 [rbp] xmm0 movsd,  16 [rbp] fld-d,  drop-dargs ;

\ --- struct return reassembly (eightbytes -> the caller's dest buffer) ---
\ Fetch a return aggregate's eightbyte classification.
: ret-eb-class ( eb -- class )  ret-cl + c@ ;

\ Calculate the remaining byte length of a return aggregate eightbyte.
: ret-eb-len   ( eb -- n )  ret-size @ swap 8 * - 0 max 8 min ;

\ register index within a class for eb 0/1 (max two eightbytes)
: ret-eb-xmm  ( eb -- n )  dup 0= if drop 0 exit then  drop 0 ret-eb-class cl_sse     = if 1 else 0 then ;

\ Choose the integer register holding a return aggregate eightbyte.
: ret-eb-irex ( eb -- n )  dup 0= if drop 0 exit then  drop 0 ret-eb-class cl_integer = if 1 else 0 then ;

\ Copy one returned aggregate eightbyte to the destination buffer.
: copy-ret-eb ( eb -- )
    dup ret-eb-class cl_integer = if
        dup ret-eb-irex if rax rdx mov, then		\ 2nd int eightbyte comes from rdx
        dup 8 * swap ret-eb-len store-i-r11 exit
    then
    dup ret-eb-class cl_sse = if
        dup ret-eb-xmm  over 8 *  [r11]  rot ret-eb-len 4 > if
            swap movsd,
        else swap movss, then  exit
    then drop ;

\ Reassemble an aggregate return in its destination buffer.
: copy-ret-struct ( -- )
    ret-mem @ 0= if			\ returned in registers (<=16): reassemble into [r11]
        0 begin dup ret-n8 @ < while dup copy-ret-eb 1+ repeat drop
    then ; 				\ sret (>16): the callee already wrote the dest

\ Recover a C aggregate return value.
: handle-struct-ret ( -- )
    r11 #dargs @ 8 * negate [rbp] mov,	\ r11 = dest (slot #dargs)
    copy-ret-struct
    rax r11 mov,			\ result = dest
    rbp #dargs @ 8 * negate #add, ; 	\ drop args + dest, leave dest as tos

\ Recover the declared C return value.
: handle-return ( -- )
    #ret @ case
        ret_none   of drop-dargs        endof
        ret_int    of result-int        endof
        ret_float  of result-float      endof
        ret_double of result-double     endof
        ret_struct of handle-struct-ret endof
    endcase ;

\ ext-inline ( addr -- ) : emit the whole wrapper body.  addr = resolved C fn.
: ext-inline ( addr -- )
    assign
    0 [rbp] rax mov,			\ spill tos -> [rbp] (slot 0)
    r11 swap #mov,			\ bake the C function address into r11
    8 [rbp] rsp mov,			\ save rsp at [rbp+8]
    rsp -16 #and,			\ 16-align rsp for the call
    stack-bytes @ ?dup if rsp swap #sub, then	\ allocate the C-stack arg area
    place-stack-args
    load-iregs
    load-fregs
    load-hidden
    rax freg# @ #mov,			\ al = number of vector regs used (variadic)
    r11 call,
    rsp 8 [rbp] mov,			\ restore rsp
    handle-return
    ret, ; 				\ wrapper returns to the Forth caller

\ ====================================================================
\ stage 4b -- library / function: (dlopen + dlsym + emit the wrapper)
\ ====================================================================
\ cmove ( src dst n -- ) : copy n bytes
def cmove ( src dst n -- )
    rcx rax mov,			\ n
    rsi -16 [rbp] mov,			\ src
    rdi -8 [rbp] mov,			\ dst
    cld, repe, movsb,
    rax -24 [rbp] mov, rbp -24 #add,	\ drop the three args
    ret,

\ Null-terminated symbol name for dlsym
create fn-buf  256 allot		\ null-terminated symbol name for dlsym

\ Null-terminated .so path for dlopen
create lib-buf 256 allot		\ null-terminated .so path for dlopen

\ Current library handle (the reference's 'LIB)
variable cur-lib			\ current library handle (the reference's 'LIB)

\ Last resolved procedure address
variable cur-proc			\ last resolved procedure address

\ >cstr ( addr len buf -- buf ) : copy to buf and append a NUL
: >cstr ( addr len buf -- buf )
    dup >r				\ R: buf
    over over + >r			\ R: buf+len, buf
    swap cmove				\ cmove( addr, buf, len )
    0 r> c!				\ buf[len] = 0
    r> ;

\ name>cstr ( -- cname ) : copy the just-parsed word ('TIB+IN>, #IN) into fn-buf
def name>cstr ( -- cname )
    0 [rbp] rax mov, rbp 8 #add,
    rax 'TIB [r13] mov, rcx IN> [r13] mov, rax rcx add,	\ push name address
    0 [rbp] rax mov, rbp 8 #add, rax #IN [r13] mov,	\ push name length
    offset fn-buf #call,		\ push &fn-buf
    offset >cstr #jmp,			\ tail: >cstr -> cname

\ resolve-proc ( -- ) : cur-proc = dlsym( cur-lib, current name )
: resolve-proc ( -- )
    name>cstr cur-lib @ swap dlsym cur-proc ! ;

\ library ( "name" "dll" "so" -- ) : dlopen the .so, remember the handle
: library ( "name" "dll" "so" -- )
    token 2drop				\ the Forth library name (unused)
    token 2drop				\ the .dll name (Windows, unused)
    token lib-buf >cstr			\ the .so path -> cstr
    258 dlopen cur-lib ! ; 		\ RTLD_NOW|RTLD_GLOBAL = 2|256
immediate

\ function: ( "name" ( sig ) -- ) : define a wrapper that calls the C function.
\ like create: flush, lay the header, emit the body, reopen scratch.  the body
\ is the System V marshalling wrapper produced by ext-inline.
def function: ( "name" ( sig ) -- )
    offset ] #call,			\ flush, r12 -> code
    offset entry, #call,		\ parse the name, lay the header (sets IN>/#IN)
    offset resolve-proc #call,		\ cur-proc = dlsym(cur-lib, name)  (before parse-args moves >IN)
    offset (parse-args) #call,		\ analyze the signature
    offset cur-proc #call,		\ push &cur-proc
    0 [rax] rax mov,			\ rax = cur-proc@ (the resolved address)
    offset ext-inline #call,		\ emit the wrapper body (ends in ret,)
    offset [ #call,			\ reopen scratch
    ret,
immediate

