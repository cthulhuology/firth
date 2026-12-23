
\ Native System V AMD64 integer/pointer calls. C preserves Firth's reserved
\ rbx/rbp/r12-r15 registers. Align the shared return stack for each C call and
\ restore it from the free data-stack cell, including when C clobbers r11.
\ Invoke a function with six integer/pointer arguments in C argument order.
def c6 ( a1 a2 a3 a4 a5 a6 fn -- result )
    0 [rbp] rsp mov, r11 rax mov,
    rdi -48 [rbp] mov, rsi -40 [rbp] mov,
    rdx -32 [rbp] mov, rcx -24 [rbp] mov,
    r8 -16 [rbp] mov, r9 -8 [rbp] mov,
    rsp -16 #and, rax rax xor, r11 call, rsp 0 [rbp] mov,
    rbp -48 #add, ret,

\ Open a NUL-terminated library path with the supplied dlopen flags.
def dlopen ( path-z flags -- handle )
    rsi rax mov, rdi -8 [rbp] mov,
    r11 LIBDL [r13] mov, r11 0 [r11] mov,
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    rbp -8 #add, ret,

\ Find a NUL-terminated symbol name in a library handle or RTLD_DEFAULT.
def dlsym ( handle symbol-z -- address )
    rsi rax mov, rdi -8 [rbp] mov,
    r11 LIBDL [r13] mov, r11 8 [r11] mov,
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    rbp -8 #add, ret,

\ Close a library handle and return dlclose's status.
def dlclose ( handle -- status )
    rdi rax mov, r11 LIBDL [r13] mov, r11 16 [r11] mov,
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    ret,

\ Return and clear the current thread's dynamic-loader error string.
def dlerror ( -- message-z )
    r11 LIBDL [r13] mov, r11 24 [r11] mov,
    0 [rbp] rax mov, rbp 8 #add,
    0 [rbp] rsp mov, rsp -16 #and, r11 call, rsp 0 [rbp] mov,
    ret,

