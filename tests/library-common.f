\ Native library-test utilities. The oracle provides a NUL-terminated test-root.

\ One reusable filename buffer inside the oracle's private directory.
create test-path-buffer 512 allot

\ Append a relative test filename to the private directory.
: test-path ( a n -- a n )
    {: a n :}
    test-root zcount test-path-buffer zplace
    test-root zcount nip dup n + 511 > s" test path too long" ?err
    test-path-buffer + a swap n move
    0 test-path-buffer test-root zcount nip + n + c!
    test-path-buffer zcount ;

\ Stop the native test immediately when an assertion fails.
: test-assert ( flag -- )
    0= if s" native library assertion failed" cli-fail then ;

\ Require an exception without letting one cross a C ABI boundary.
: test-reject ( xt -- )
    catch 0<> test-assert ;

