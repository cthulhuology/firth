\ Native FUSE ABI and callback regression tests.

\ Call the abi_layout library entry point.
function: abi_layout ( operations stat fi args buffer epoll -- n )

\ Call the abi_offsets library entry point.
function: abi_offsets ( offsets -- n )

\ Call the abi_args library entry point.
function: abi_args ( args -- n )

\ Call the abi_example library entry point.
function: abi_example ( operations -- n )

\ Call the abi_guard library entry point.
function: abi_guard ( operations -- n )

\ Reserve storage for operations.
create operations /fuse-operations allot

\ Reserve storage for args.
create args /fuse-args allot

\ Reserve storage for vector.
create vector 3 cells allot

\ Reserve storage for offsets.
create offsets fuse-op-getattr , fuse-op-truncate , fuse-op-open , fuse-op-read ,
   fuse-op-write , fuse-op-release , fuse-op-readdir , fuse-op-poll ,

\ Reserve storage for rx.
create rx /fuse-buffer allot

\ Store native state.
variable native

\ Implement check.
: check ( flag -- ) 0= if s" FUSE test assertion failed" fuse-diagnostic -1 throw then ;

\ Implement fail read.
: fail-read 2drop 2drop drop -999 throw ;

\ Implement fuse regressions.
: fuse-regressions
   fuse_version dup 300 >= swap 400 < and check
   /fuse-operations /fuse-stat /fuse-file-info /fuse-args /fuse-buffer /fuse-epoll-event abi_layout check
   offsets abi_offsets check operations example-install
   operations abi_example 0= check
   z" forth-fuse3-test" vector ! z" -d" vector cell+ ! 0 vector 2 cells + !
   2 vector args fuse-args! args abi_args check
   args operations /fuse-operations 0 fuse_new_31 dup native ! 0<> check
   native @ fuse-fd -1 = check
   native @ fuse_get_session fuse_session_exited 0= check
   native @ fuse_exit native @ fuse_get_session fuse_session_exited 0<> check
   native @ fuse_destroy args fuse_opt_free_args
   rx fuse-buffer-init rx fuse-buffer-close rx fuse-buffer-close
   ['] fail-read is fuse-read
   operations abi_guard check
    ;


fuse-regressions

." fuse regressions passed" cr

