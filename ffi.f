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
    ret, ;			\ status (rax) is tos

\ dlerror ( -- msg )
: dlerror
    r11 LIBDL [r13] mov, r11 24 [r11] mov,	\ r11 = dlerror
    0 [rbp] rax mov, rbp 8 #add,		\ push: make room (save old tos)
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    ret, ;			\ msg (rax) is tos
