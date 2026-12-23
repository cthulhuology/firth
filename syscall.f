
\ syscall.f
\
\ linux x86-64 syscalls, in syscall-number order.  args are pushed in C order
\ (arg1 first), then the syscall number last -- and since tos lives in rax, the
\ number is already in rax.  sys6 loads the six cells below it into the ABI arg
\ registers (arg1->rdi arg2->rsi arg3->rdx arg4->r10 arg5->r8 arg6->r9), issues
\ the call, then drops those six cells so the result (rax) is the tos.  a K-arg
\ call pads with (6-K) zeros before the number, e.g. sys_exit ( flag -- ) runs
\ with ( flag 0 0 0 0 0 60 ) : rdi=flag, rax=60.
def sys6
   rdi -48 [rbp] mov,
   rsi -40 [rbp] mov,
   rdx -32 [rbp] mov,
   r10 -24 [rbp] mov,
   r8  -16 [rbp] mov,
   r9   -8 [rbp] mov,
   syscall,
   rbp -48 #add,		\ drop the 6 arg/pad cells; result (rax) stays as tos
   ret,

\ Invoke the Linux read syscall.
: sys_read,          ( fd buf count -- n )             0 0 0     0 sys6 ;

\ Invoke the Linux write syscall.
: sys_write,         ( fd buf count -- n )             0 0 0     1 sys6 ;

\ Invoke the Linux open syscall.
: sys_open,          ( path flags mode -- fd )         0 0 0     2 sys6 ;

\ Invoke the Linux close syscall.
: sys_close,         ( fd -- f )                   0 0 0 0 0     3 sys6 ;

\ Invoke the Linux stat syscall.
: sys_stat,          ( path buf -- f )               0 0 0 0     4 sys6 ;

\ Invoke the Linux fstat syscall.
: sys_fstat,         ( fd buf -- f )                 0 0 0 0     5 sys6 ;

\ Invoke the Linux lseek syscall.
: sys_lseek,         ( fd off whence -- o )            0 0 0     8 sys6 ;

\ Invoke the Linux mmap syscall.
: sys_mmap,          ( a n p f fd o -- a )                       9 sys6 ;

\ Invoke the Linux mprotect syscall.
: sys_mprotect,      ( a n p -- f )                    0 0 0    10 sys6 ;

\ Invoke the Linux munmap syscall.
: sys_munmap,        ( a n -- f )                    0 0 0 0    11 sys6 ;

\ Invoke the Linux brk syscall.
: sys_brk,           ( addr -- a )                 0 0 0 0 0    12 sys6 ;

\ Invoke the Linux sigaction syscall.
: sys_sigaction,     ( s a o n -- f )                    0 0    13 sys6 ;

\ Invoke the Linux sigreturn syscall.
: sys_sigreturn,     ( -- )                      0 0 0 0 0 0    15 sys6 ;

\ Invoke the Linux ioctl syscall.
: sys_ioctl,         ( fd req arg -- f )               0 0 0    16 sys6 ;

\ Invoke the Linux access syscall.
: sys_access,        ( path mode -- f )              0 0 0 0    21 sys6 ;

\ Invoke the Linux pipe syscall.
: sys_pipe,          ( fds -- f )                  0 0 0 0 0    22 sys6 ;

\ Invoke the Linux dup syscall.
: sys_dup,           ( fd -- fd )                  0 0 0 0 0    32 sys6 ;

\ Invoke the Linux dup2 syscall.
: sys_dup2,          ( old new -- fd )               0 0 0 0    33 sys6 ;

\ Invoke the Linux nanosleep syscall.
: sys_nanosleep,     ( req rem -- f )                0 0 0 0    35 sys6 ;

\ Invoke the Linux getpid syscall.
: sys_getpid,        ( -- pid )                  0 0 0 0 0 0    39 sys6 ;

\ Invoke the Linux fork syscall.
: sys_fork,          ( -- pid )                  0 0 0 0 0 0    57 sys6 ;

\ Invoke the Linux execve syscall.
: sys_execve,        ( path argv envp -- f )           0 0 0    59 sys6 ;

\ Invoke the Linux exit syscall.
: sys_exit,          ( n -- )                      0 0 0 0 0    60 sys6 ;

\ Invoke the Linux wait syscall.
: sys_wait,          ( pid st opt ru -- f )              0 0    61 sys6 ;

\ Invoke the Linux kill syscall.
: sys_kill,          ( pid sig -- f )                0 0 0 0    62 sys6 ;

\ Invoke the Linux fsync syscall.
: sys_fsync,         ( fd -- f )                   0 0 0 0 0    74 sys6 ;

\ Invoke the Linux ftruncate syscall.
: sys_ftruncate,     ( fd len -- f )                 0 0 0 0    77 sys6 ;

\ Invoke the Linux getcwd syscall.
: sys_getcwd,        ( buf n -- a )                  0 0 0 0    79 sys6 ;

\ Invoke the Linux rename syscall.
: sys_rename,        ( old new -- f )                0 0 0 0    82 sys6 ;

\ Invoke the Linux mkdir syscall.
: sys_mkdir,         ( path mode -- f )              0 0 0 0    83 sys6 ;

\ Invoke the Linux unlink syscall.
: sys_unlink,        ( path -- f )                 0 0 0 0 0    87 sys6 ;

\ Invoke the Linux readlink syscall.
: sys_readlink,      ( path buf n -- n )               0 0 0    89 sys6 ;

\ Invoke the Linux chmod syscall.
: sys_chmod,         ( path mode -- f )              0 0 0 0    90 sys6 ;

\ Invoke the Linux fchmod syscall.
: sys_fchmod,        ( fd mode -- f )                0 0 0 0    91 sys6 ;

\ Invoke the Linux sigaltstack syscall.
: sys_sigaltstack,   ( ss old -- f )                 0 0 0 0   131 sys6 ;

\ Invoke the Linux arch_prctl syscall.
: sys_arch_prctl,    ( code addr -- f )              0 0 0 0   158 sys6 ;

\ Invoke the Linux getdents syscall.
: sys_getdents,      ( fd dp n -- n )                  0 0 0   217 sys6 ;

\ Invoke the Linux clock_gettime syscall.
: sys_clock_gettime, ( clk tp -- f )                 0 0 0 0   228 sys6 ;

\ Invoke the Linux exit_group syscall.
: sys_exit_group,    ( status -- )                 0 0 0 0 0   231 sys6 ;

\ Invoke the Linux openat syscall.
: sys_openat,        ( dfd path flags mode -- fd )       0 0   257 sys6 ;

\ Invoke the Linux memfd syscall.
: sys_memfd,         ( name flags -- fd )            0 0 0 0   319 sys6 ;

\ Invoke the Linux execveat syscall.
: sys_execveat,      ( dfd path argv envp flags -- f )     0   322 sys6 ;

