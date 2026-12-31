
\ Count live-image process checks without relying on editor layout tests.
variable jf-checks

\ Report a failure while ensuring managed processes cannot leak from the test.
: jf-ok ( flag -- )
    1 jf-checks +! 0= if
        0 to cli-writer s" fork regression " type jf-checks @ . cr
        ed-log @ ed-log-length @ type ed-jobs-close 1 sys_exit_group,
    then ;

\ Retain a child PID while testing native input boundaries.
variable jf-pid

\ Application data must be copied from the live session rather than rebuilt.
123 value jf-setting

\ Session definitions must be callable in a child without replaying their source.
: jf-live ( -- n ) jf-setting 2 + ;

\ Find bytes in the complete transcript, including asynchronously collected output.
: jf-log? ( a n -- flag )
    {: a n :} ed-log-length @ n < if 0 exit then
    ed-log-length @ n - 1+ 0 do ed-log @ i + n a n compare 0= if -1 unloop exit then loop 0 ;

\ Await and reap only the requested child, keeping output capture nonblocking.
: jf-wait ( pid -- status )
    {: | record :} ed-job-find to record record 0<> jf-ok
    1500 0 do
        ed-jobs-poll record 24 + @ 2 = if record 16 + @ unloop exit then ed-job-pause
    loop 0 jf-ok -1 ;

\ Fork ordinary scratch code after earlier instructions have executed.
777 { jf-live . cr 999 to jf-setting } dup jf-pid ! jf-wait 0= jf-ok

777 = jf-ok jf-setting 123 = jf-ok s" 125 " jf-log? jf-ok

\ Preserve parent execution order after the closing brace on the same input line.
{ s" child-ordered" type } 42 + 42 - jf-wait 0= jf-ok

s" child-ordered" jf-log? jf-ok

\ Quoted delimiters and character operands must not close the block.
{ s" } {" type [char] } emit ( } { ) s" quoted-passed" type } jf-wait 0= jf-ok

s" } {}quoted-passed" jf-log? jf-ok

\ Line comments hide delimiter tokens, including across physical input boundaries.
{ jf-live . \ } ignored closing delimiter
  s" multiline-passed" type
} jf-wait 0= jf-ok

s" multiline-passed" jf-log? jf-ok

\ Definitions compiled only in the child must not become visible in the parent.
{ : jf-child-only 91 ; [ jf-child-only . } jf-wait 0= jf-ok

s" jf-child-only" dev-find 0= jf-ok s" 91 " jf-log? jf-ok

\ A definition can retain and launch a source block repeatedly at runtime.
: jf-launch { jf-live . s" definition-passed" type } ;

jf-launch jf-wait 0= jf-ok jf-launch jf-wait 0= jf-ok

s" definition-passed" jf-log? jf-ok

\ A blank line inside a quoted child block must not end its parent's definition body.
: jf-multiline
    { s" first-definition-line" type

      s" second-definition-line" type
    } ;

jf-multiline jf-wait 0= jf-ok

s" first-definition-linesecond-definition-line" jf-log? jf-ok

\ A native fault is reported as a child signal while the parent keeps its stack.
888 { 0 @ drop } jf-wait 11 = jf-ok 888 = jf-ok

\ Clearing the display preserves asynchronous output and its full exported archive.
ed-log-clear { s" after-clear-child" type } jf-wait 0= jf-ok

s" after-clear-child" jf-log? jf-ok ed-log-length @ ed-log-start @ > jf-ok

\ Both text streams enter the transcript without treating shell stderr as a parent compile failure.
{ s" stdout-child" type s" stderr-child" diagnostic } jf-wait 0= jf-ok

s" stdout-childstderr-child" jf-log? jf-ok

\ Output larger than a pipe buffer must be drained while the child is still running.
{ 20000 0 do 120 emit loop s" large-passed" type } jf-wait 0= jf-ok

s" large-passed" jf-log? jf-ok

\ Unknown words fail only their child; later source on that child line must not execute.
{ no-such-child-word s" wrong-child-tail" type } jf-wait 256 = jf-ok

s" unknown word in child: no-such-child-word" jf-log? jf-ok s" wrong-child-tail" jf-log? 0= jf-ok

\ Throwing an exception cannot unwind inherited catch frames in the parent.
{ s" child exception" errmsg! -2 throw } jf-wait 256 = jf-ok

s" child exception" jf-log? jf-ok

\ Explicit bye exits the child, even after a library has created worker threads.
{ s" child-bye" type bye } jf-wait 0= jf-ok

s" child-bye" jf-log? jf-ok

\ Nested blocks forward their output and complete before their owning child exits.
{ { s" nested-child" type } drop } jf-wait 0= jf-ok

s" nested-child" jf-log? jf-ok

\ Forking must preserve all eight floating registers in both parent and child.
1e 2e 3e 4e 5e 6e 7e 8e

{ fdepth 8 = require f>s 8 = require f>s 7 = require s" float-child" type } jf-wait 0= jf-ok

fdepth 8 = jf-ok f>s 8 = jf-ok f>s 7 = jf-ok f>s 6 = jf-ok f>s 5 = jf-ok

f>s 4 = jf-ok f>s 3 = jf-ok f>s 2 = jf-ok f>s 1 = jf-ok

s" float-child" jf-log? jf-ok

\ A running child must not prevent the parent from inspecting or stopping it.
{ begin again } dup jf-pid ! dup job-stop jf-wait 15 = jf-ok

jf-pid @ ed-job-find 0= jf-ok

\ Closing a session must terminate and reap remaining managed children.
{ begin again } jf-pid ! ed-jobs-close

jf-pid @ ed-job-wait 1 0 sys_wait, -10 = jf-ok

\ A run-selected stream must finish in its child rather than consuming parent REPL input.
{ s" /dev/null" run } jf-wait 0= jf-ok

\ Native C stdio must be flushed into the transcript when the child completes.
library libc libc.dll libc.so.6

\ Exercise a buffered native writer independently of Firth's text hook.
function: puts ( a -- i )

{ s" buffered-native-child" >path puts drop } jf-wait 0= jf-ok

s" buffered-native-child" jf-log? jf-ok

\ Armed parent breakpoints remain armed, while their child copies execute freely.
: jf-break-target s" breakpoint-child" type ;

s" jf-break-target" dev-find @ >code break-at

{ jf-break-target } jf-wait 0= jf-ok

s" jf-break-target" dev-find @ >code c@ 204 = jf-ok unbreak-all traps-off

s" breakpoint-child" jf-log? jf-ok

\ Saturation must report an error without unwinding the editor or changing existing children.
: jf-full
    16 0 do s" begin ed-job-pause again" ed-fork-start 0> jf-ok loop
    ['] ed-output to cli-writer 555 s" 1 2 + ." ed-fork-launch -1 = jf-ok 555 = jf-ok 0 to cli-writer
    s" all sixteen child slots are busy" jf-log? jf-ok ed-jobs-close ;

jf-full

\ Retain the parent's environment pointer to detect accidental parent-side changes.
variable jf-parent-presentation

\ Record lifecycle ordering in ordinary copy-on-write application storage.
variable jf-lifecycle

\ Mark foreign resources released before the process image is copied.
: jf-release ( -- ) jf-lifecycle @ 0= require 1 jf-lifecycle ! ;

\ Restore resources only in the parent, after its child record is registered.
: jf-restore ( -- )
    jf-lifecycle @ 1 = require
    0 16 0 do i ed-job-slot 24 + @ 1 = or loop require 2 jf-lifecycle ! ;

\ The child sees released resources and cannot invoke the parent's window hooks.
: jf-released-child ( -- )
    jf-lifecycle @ 1 = require ed-fork-release @ 0= require ed-fork-restore @ 0= require
    { jf-lifecycle @ 1 = require } drop s" released-child" type ;

['] jf-release ed-fork-release ! ['] jf-restore ed-fork-restore !

{ jf-released-child } jf-wait 0= jf-ok jf-lifecycle @ 2 = jf-ok

0 ed-fork-release ! 0 ed-fork-restore ! s" released-child" jf-log? jf-ok

\ Default presentation must leave the inherited environment exactly as it was.
s" LIBGL_ALWAYS_SOFTWARE" >path getenv jf-parent-presentation !

0 ed-fork-software ! ed-fork-presentation

s" LIBGL_ALWAYS_SOFTWARE" >path getenv jf-parent-presentation @ = jf-ok

\ Check the child presentation choice without requiring a display or installed graphics driver.
: jf-presentation-child
    1 ed-fork-software ! ed-fork-presentation
    s" LIBGL_ALWAYS_SOFTWARE" >path getenv dup 0<> require
    zcount s" 1" compare 0= require s" presentation-child" type ;

s" LIBGL_ALWAYS_SOFTWARE" >path getenv jf-parent-presentation !

{ jf-presentation-child } jf-wait 0= jf-ok

s" LIBGL_ALWAYS_SOFTWARE" >path getenv jf-parent-presentation @ = jf-ok

s" presentation-child" jf-log? jf-ok

\ The live cache recognizer must distinguish FFI bindings from ordinary application code.
s" InitWindow" dev-find ed-fork-raylib-cache 0<> jf-ok

s" jf-live" dev-find ed-fork-raylib-cache 0= jf-ok

\ All process-local child records are discarded by save and clean rebuild.
depth 0= jf-ok

s" live-image fork blocks passed" type cr bye
