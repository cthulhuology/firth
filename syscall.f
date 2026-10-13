\ syscall.f

: sys6 
   rdi -48 [rbp] mov,
   rsi -40 [rbp] mov,
   rdx -32 [rbp] mov,
   r10 -24 [rbp] mov,
   r8  -16 [rbp] mov,
   r9   -8 [rbp] mov,
   syscall,
   ret ;

: sys_read,        ( a n -- n ) 0 0 0 0         0 sys6 ; 
: sys_write,       ( a n -- n ) 0 0 0 0         1 sys6 ;
: sys_open,        ( a n -- n ) 0 0 0 0         2 sys6 ;
: sys_close,       ( a n -- n ) 0 0 0 0 0       3 sys6 ;
: sys_mmap,        ( a n p f fd o -- a )        9 sys6 ;
: sys_mprotect     ( a n p -- f ) 0 0 0        10 sys6 ;
: sys_munmap,      ( a n -- f ) 0 0 0 0        11 sys6 ;
: sys_sigaction,   ( s a o n -- f)  0 0        13 sys6 ;
: sys_sigreturn,   ( -- )       0 0 0 0 0 0    15 sys6 ;
: sys_ioctl,       ( -- )       0 0 0          16 sys6 ;
: sys_getpid,      ( -- )       0 0 0 0 0 0    39 sys6 ;
: sys_fork,        ( -- )       0 0 0 0 0 0    57 sys6 ;
: sys_execve,      ( -- )       0 0 0          59 sys6 ;
: sys_exit,        ( n -- )     0 0 0 0 0      60 sys6 ;
: sys_wait,        ( -- )       0 0 0 0        61 sys6 ;
: sys_kill,        ( -- )       0 0 0 0        62 sys6 ;
: sys_fsync,       ( -- )       0 0 0 0 0      74 sys6 ;
: sys_getcwd,      ( -- )       0 0 0 0        79 sys6 ;
: sys_mkdir,       ( -- )       0 0 0 0        83 sys6 ;
: sys_unlink,      ( -- )       0 0 0 0 0      87 sys6 ;
: sys_sigaltstack, ( -- )       0 0 0 0       131 sys6 ;
: sys_getdents,    ( -- )       0 0 0         217 sys6 ;
: sys_memfd,       ( -- )       0 0 0 0       319 sys6 ;
: sys_execveat,    ( -- )       0             322 sys6 ;

