\ libfuse 3 high-level ABI, Linux x86_64 / Firth. API version 31.
\ Single Forth thread only. No model, HTTP or GPU dependencies.

\ Select the shared library for the following bindings.
library portlib portlib.dll libfuse3.so.3

\ fuse version.
function: fuse_version ( -- n )

\ fuse new 31.
function: fuse_new_31 ( args operations bytes data -- f )

\ fuse mount.
function: fuse_mount ( f path -- n )

\ fuse unmount.
function: fuse_unmount ( f -- )

\ fuse destroy.
function: fuse_destroy ( f -- )

\ fuse loop.
function: fuse_loop ( f -- n )

\ fuse exit.
function: fuse_exit ( f -- )

\ fuse get session.
function: fuse_get_session ( f -- session )

\ fuse get context.
function: fuse_get_context ( -- context )

\ fuse session fd.
function: fuse_session_fd ( session -- fd )

\ fuse session receive buf.
function: fuse_session_receive_buf ( session buffer -- n )

\ fuse session process buf.
function: fuse_session_process_buf ( session buffer -- )

\ fuse session exited.
function: fuse_session_exited ( session -- n )

\ fuse session exit.
function: fuse_session_exit ( session -- )

\ fuse set signal handlers.
function: fuse_set_signal_handlers ( session -- n )

\ fuse remove signal handlers.
function: fuse_remove_signal_handlers ( session -- )

\ fuse notify poll.
function: fuse_notify_poll ( pollhandle -- n )

\ fuse pollhandle destroy.
function: fuse_pollhandle_destroy ( pollhandle -- )

\ fuse opt free args.
function: fuse_opt_free_args ( args -- )

\ Select the shared library for the following bindings.
library portlib portlib.dll libc.so.6

\ getuid.
function: getuid ( -- uid )

\ getgid.
function: getgid ( -- gid )

\ Optional indirect C call: the libfuse readdir filler is a function pointer.
: fuse-directory-fill ( buffer name stat offset flags function -- n )
    0 swap c6 ;

\ /fuse operations.
336 constant /fuse-operations

\ /fuse args.
24 constant /fuse-args

\ /fuse buffer.
40 constant /fuse-buffer

\ /fuse file info.
40 constant /fuse-file-info

\ /fuse stat.
144 constant /fuse-stat

\ fuse op readlink.
8 constant fuse-op-readlink

\ fuse op getattr.
0 constant fuse-op-getattr

\ fuse op truncate.
88 constant fuse-op-truncate

\ fuse op open.
96 constant fuse-op-open

\ fuse op read.
104 constant fuse-op-read

\ fuse op write.
112 constant fuse-op-write

\ fuse op release.
136 constant fuse-op-release

\ fuse op readdir.
192 constant fuse-op-readdir

\ fuse op poll.
280 constant fuse-op-poll

\ fuse enoent.
-2 constant fuse-enoent

\ fuse eio.
-5 constant fuse-eio

\ fuse eacces.
-13 constant fuse-eacces

\ fuse einval.
-22 constant fuse-einval

\ fuse erofs.
-30 constant fuse-erofs

\ fuse enosys.
-38 constant fuse-enosys

\ Imported C int results are normalized explicitly on this 64-bit host.

\ fuse int.
: fuse-int ( n -- signed ) $ffffffff and dup $80000000 and if $100000000 - then ;

\ fuse diagnostic.
: fuse-diagnostic ( address bytes -- )
   begin dup while 2 -rot 2dup >r >r write fuse-int
      dup 0> 0= if drop r> r> 2drop exit then
      r> r> rot /string repeat 2drop ;

\ fuse ops clear.
: fuse-ops-clear ( operations -- ) /fuse-operations erase ;

\ fuse op!.
: fuse-op! ( callback offset operations -- )
   {: callback offset ops :}
   offset 0< offset /fuse-operations >= or offset 7 and or
      s" invalid fuse operation offset" ?err callback ops offset + ! ;

\ fuse args!.
: fuse-args! ( argc argv args -- )
   {: count vector args :} args /fuse-args erase count args l! vector args 8 + ! ;

\ fuse file handle@.
: fuse-file-handle@ ( fi -- handle ) 16 + @ ;

\ fuse file handle!.
: fuse-file-handle! ( handle fi -- ) 16 + ! ;

\ fuse file flags@.
: fuse-file-flags@ ( fi -- flags ) l@ ;

\ fuse direct io!.
: fuse-direct-io! ( fi -- ) 4 + dup l@ 2 or swap l! ;

\ fuse stat!.
: fuse-stat! ( mode bytes stat -- )
   {: mode bytes stat :} stat /fuse-stat erase mode stat 24 + l!
   mode $f000 and $4000 = if 2 else 1 then stat 16 + !
   getuid stat 28 + l! getgid stat 32 + l! bytes stat 48 + ! ;

\ A snapshot/string read honoring offset and caller capacity. No terminator.

\ fuse read slice.
: fuse-read-slice ( source bytes destination capacity offset -- copied )
   {: source bytes destination capacity offset | count :}
   offset 0< bytes 0< or capacity 0< or if fuse-einval exit then offset bytes >= if 0 exit then
   bytes offset - capacity min to count source offset + destination count move count ;

\ fuse fill.
: fuse-fill ( buffer z-name stat next-offset flags filler -- full? )
   fuse-directory-fill fuse-int ;

\ fuse fd.
: fuse-fd ( f -- fd ) fuse_get_session fuse_session_fd fuse-int ;

\ Caller owns this receive buffer. Init once, reuse after processing, free
\ memory at shutdown. libfuse owns any internal splice fd; do not close it.

\ fuse buffer init.
: fuse-buffer-init ( buffer -- ) /fuse-buffer erase ;

\ fuse buffer close.
: fuse-buffer-close ( buffer -- ) dup 16 + @ ?dup if free throw then fuse-buffer-init ;

\ fuse receive.
: fuse-receive ( f buffer -- n ) swap fuse_get_session swap fuse_session_receive_buf fuse-int ;

\ fuse process.
: fuse-process ( f buffer -- ) swap fuse_get_session swap fuse_session_process_buf ;

\ Guard the complete zero-argument callback body, not individual operations.
\ Never unwind a Forth exception through libfuse's C stack.

\ fuse callback.
: fuse-callback ( xt -- result )
   catch ?dup if s" forth-fuse3: callback THROW " fuse-diagnostic
      dup 0< if s" -" fuse-diagnostic negate then
      0 <# #s #> fuse-diagnostic s" ; returning EIO" fuse-diagnostic
      10 pad c! pad 1 fuse-diagnostic fuse-eio then ;

