
\ Native System V AMD64 integer/pointer calls. C preserves Firth's reserved
\ rbx/rbp/r12-r15 registers. Align the shared return stack for each C call and
\ preserve its x87 stack through the shared ccall, emitter.
\ Invoke a function with six integer/pointer arguments in C argument order.
def c6 ( a1 a2 a3 a4 a5 a6 fn -- result )
    r11 rax mov,
    rdi -48 [rbp] mov, rsi -40 [rbp] mov,
    rdx -32 [rbp] mov, rcx -24 [rbp] mov,
    r8 -16 [rbp] mov, r9 -8 [rbp] mov,
    rax rax xor, ccall,
    rbp -48 #add, ret,

\ Open a NUL-terminated library path with the supplied dlopen flags.
def dlopen ( path-z flags -- handle )
    rsi rax mov, rdi -8 [rbp] mov,
    r11 LIBDL [r13] mov, r11 0 [r11] mov,
    ccall,
    rbp -8 #add, ret,

\ Find a NUL-terminated symbol name in a library handle or RTLD_DEFAULT.
def dlsym ( handle symbol-z -- address )
    rsi rax mov, rdi -8 [rbp] mov,
    r11 LIBDL [r13] mov, r11 8 [r11] mov,
    ccall,
    rbp -8 #add, ret,

\ Close a library handle and return dlclose's status.
def dlclose ( handle -- status )
    rdi rax mov, r11 LIBDL [r13] mov, r11 16 [r11] mov,
    ccall,
    ret,

\ Return and clear the current thread's dynamic-loader error string.
def dlerror ( -- message-z )
    r11 LIBDL [r13] mov, r11 24 [r11] mov,
    0 [rbp] rax mov, rbp 8 #add,
    ccall,
    ret,

