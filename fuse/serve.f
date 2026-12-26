\ Foreground configuration filesystem driver. Paths are counted strings.

\ Keep the operation table alive until unmount and destroy complete.
create fuse-demo-operations /fuse-operations allot

\ Keep libfuse's argument storage alive through the filesystem lifetime.
create fuse-demo-args /fuse-args allot

\ Argument copies are owned by the live libfuse process.
fuse-demo-args /fuse-args volatile

\ Borrow these option strings for the duration of fuse_new_31.
create fuse-demo-vector 4 cells allot

\ Copy the mount path before calling libfuse.
create fuse-demo-path 256 allot

\ Track resources for partial-open cleanup.
variable fuse-demo-filesystem

\ A filesystem must be unmounted before it is destroyed.
variable fuse-demo-mounted

\ Remove only the signal handlers this driver installed.
variable fuse-demo-signals

\ Select the serial library loop or the serial epoll receive/process loop.
variable fuse-demo-epoll

\ These handles have no meaning in a later saved process.
fuse-demo-filesystem 4 cells volatile

\ Tear down acquired resources in reverse order after either success or failure.
: fuse-demo-close ( -- )
    fuse-demo-filesystem @ ?dup if
        fuse-demo-signals @ if
            dup fuse_get_session fuse_remove_signal_handlers
            0 fuse-demo-signals !
        then
        fuse-demo-mounted @ if dup fuse_unmount 0 fuse-demo-mounted ! then
        fuse_destroy 0 fuse-demo-filesystem !
    then
    fuse-demo-args fuse_opt_free_args ;

\ Mount and serve the example policy; the caller guarantees eventual cleanup.
: fuse-demo-run ( a n -- )
    dup 255 > s" FUSE mount path exceeds 255 bytes" ?err
    fuse-demo-path zplace
    fuse-demo-operations example-install
    z" firth-fuse" fuse-demo-vector !
    z" -o" fuse-demo-vector cell+ !
    z" default_permissions,attr_timeout=0,entry_timeout=0,negative_timeout=0"
    fuse-demo-vector 2 cells + !
    0 fuse-demo-vector 3 cells + !
    3 fuse-demo-vector fuse-demo-args fuse-args!
    fuse-demo-args fuse-demo-operations /fuse-operations 0 fuse_new_31
    dup fuse-demo-filesystem ! 0= s" cannot create FUSE filesystem" ?err
    fuse-demo-filesystem @ fuse-demo-path fuse_mount fuse-int
    s" cannot mount FUSE filesystem" ?err
    true fuse-demo-mounted !
    fuse-demo-filesystem @ fuse_get_session fuse_set_signal_handlers fuse-int
    s" cannot install FUSE signal handlers" ?err
    true fuse-demo-signals !
    fuse-demo-filesystem @ fuse-demo-epoll @ if
        example-epoll-loop
    else
        fuse_loop fuse-int
    then
    s" FUSE event loop failed" ?err ;

\ Serve a mount path using a selected loop, containing partial-open failures.
: fuse-demo ( a n epoll? -- )
    fuse-demo-epoll !
    ['] fuse-demo-run catch >r
    fuse-demo-close
    r> ?dup if >r 2drop r> throw then ;

\ Serve the live configuration filesystem through libfuse's serial loop.
: fuse-serve ( a n -- )
    false fuse-demo ;

\ Serve the live configuration filesystem through the serial epoll loop.
: fuse-serve-epoll ( a n -- )
    true fuse-demo ;

