\ Prove combined-image bye terminates a foreign worker without a GPU or window.
library el-exit-libc libc.dll libc.so.6

\ Start a native C worker; its function never accesses Firth stacks.
function: pthread_create ( a a a a -- a )

\ Hold the opaque pthread identifier until the process exits.
create el-exit-thread 8 allot

\ Start a C pause call that would otherwise keep the process alive after sys_exit.
: el-exit-worker ( -- )
    s" libc.so.6" open-library dup 0<> require
    s" pause" find-symbol dup 0<> require
    el-exit-thread 0 rot 0 pthread_create 0= require ;

el-exit-worker bye

