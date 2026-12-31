
\ Preserve the selected foreign library while binding shell capture helpers.
library-offset @ constant ed-shell-library-offset

\ Preserve the selected foreign library name length.
library-length @ constant ed-shell-library-length

\ Open a pipe from a shell subprocess using the platform C runtime.
library libc libc.dll libc.so.6

\ Start a shell command with its standard output connected to a stream.
function: popen ( a a -- a )

\ Obtain the descriptor for reading available subprocess output.
function: fileno ( a -- i )

\ Reap a shell subprocess and return its system-compatible wait status.
function: pclose ( a -- i )

\ Restore the foreign library selected by the surrounding package.
ed-shell-library-offset library-offset !

\ Restore the foreign library name length selected by the surrounding package.
ed-shell-library-length library-length !
