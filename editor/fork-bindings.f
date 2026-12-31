
\ Preserve the surrounding library while binding process lifecycle functions.
library-offset @ constant ed-fork-library-offset

\ Preserve the surrounding library path length.
library-length @ constant ed-fork-library-length

\ Use libc fork so registered libc and driver fork handlers run.
library libc libc.dll libc.so.6

\ Duplicate the live process, including its current dictionary and data.
function: fork ( -- i )

\ Locate the loaded graphics library for an independent child instance.
function: dladdr ( a a -- i )

\ Flush native stdio before forking and before a child exits.
function: fflush ( a -- i )

\ Select a child-only graphics environment without changing the parent's environment.
function: setenv ( a a i -- i )

\ Inspect the inherited environment when checking child presentation isolation.
function: getenv ( a -- a )

\ Restore the surrounding foreign library path.
ed-fork-library-offset library-offset !

\ Restore the surrounding foreign library path length.
ed-fork-library-length library-length !

