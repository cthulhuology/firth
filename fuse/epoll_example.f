\ Standalone integration example: single-reader epoll + FUSE receive/process.
\ RDNA can register the same borrowed fuse-fd in its own larger event loop.

\ Select the shared library for the following bindings.
library portlib portlib.dll libc.so.6

\ epoll create1.
function: epoll_create1 ( flags -- fd )

\ epoll ctl.
function: epoll_ctl ( fd operation target event -- n )

\ epoll wait.
function: epoll_wait ( fd events maximum timeout -- n )

\ close.
function: close ( fd -- n )

\   errno location.
function: __errno_location ( -- address )

\ event.
create event 12 allot

\ receive buffer.
create receive-buffer /fuse-buffer allot

\ Receive storage may contain an allocation owned by the current process.
receive-buffer /fuse-buffer volatile

\ poll fd.
variable poll-fd -1 poll-fd !

\ filesystem.
variable filesystem

\ cleanup.
: cleanup
   poll-fd @ -1 <> if poll-fd @ close drop -1 poll-fd ! then
   receive-buffer fuse-buffer-close ;

\ worker.
: worker ( -- result )
   $80000 epoll_create1 fuse-int dup poll-fd ! 0< if -1 throw then
   event 12 erase $19 event l! filesystem @ fuse-fd event 4 + !
   poll-fd @ 1 filesystem @ fuse-fd event epoll_ctl fuse-int if -1 throw then
   begin filesystem @ fuse_get_session fuse_session_exited 0= while
      poll-fd @ event 1 -1 epoll_wait fuse-int
      dup 0< if drop __errno_location l@ 4 <> if -1 throw then else
         if filesystem @ receive-buffer fuse-receive
            dup 0= if exit then
            dup 0< if dup -4 <> if exit then drop else
               drop filesystem @ receive-buffer fuse-process then
         then
      then
   repeat 0 ;

\ /fuse epoll event.
12 constant /fuse-epoll-event

\ example epoll loop.
: example-epoll-loop ( f -- result )
   filesystem ! receive-buffer fuse-buffer-init
   ['] worker catch ?dup if drop fuse-eio then >r cleanup r> ;

