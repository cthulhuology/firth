\ File and unsigned-field helpers shared by the native library ports.

\ Create or truncate a file using an ANS access mode.
: create-file ( a n fam -- fd ior )
    >r >path r> 576 or 384 sys_open,
    dup 0< if drop 0 -1 else 0 then ;

\ Write all requested bytes, retrying interrupted writes.
: write-file ( a n fd -- ior )
    {: a n fd | written :}
    begin n 0> while
        fd a n sys_write, to written
        written -4 <> if
            written 0> 0= if -1 exit then
            a written + to a n written - to n
        then
    repeat 0 ;

\ Return an unsigned little-endian 32-bit field.
def u32-field@ ( a -- u )
    rax 0 [rax] movl,
    ret,

\ Map file bytes with the Linux x86_64 mmap ABI.
: mmap ( address bytes protection flags fd offset -- address )
    sys_mmap, dup 0< if drop -1 then ;

\ Release an mmap range.
: munmap ( address bytes -- ior )
    sys_munmap, ;

\ Counted text for the full unsigned cell range.
: unsigned-text ( u -- a n )
    holdbuf 128 + holdp !
    begin
        dup 0< if
            \ Divide by ten without signed overflow: halve, divide by five.
            dup 1 and >r 1 rshift 5 /mod swap 2* r> +
        else
            10 /mod swap
        then
        48 + -1 holdp +! holdp @ c!
        dup 0=
    until
    drop holdp @ holdbuf 128 + over - ;

\ Print an unsigned cell and its following space.
: u. ( u -- )
    unsigned-text type space ;

\ Keep callback and exception machine pointers out of saved images.
cb-frame cell volatile

\ Callback stack contents belong to the process that invoked the callback.
cb-stack 4096 volatile

\ Catch frames retain native return-stack addresses only while unwinding.
catch-rsp-off >dfa 32 cells volatile

\ A saved CLI restarts outside every live catch scope.
catch-sp-off >dfa cell volatile

\ Catch frames retain data-stack addresses only while unwinding.
catch-rbp-off >dfa 32 cells volatile

