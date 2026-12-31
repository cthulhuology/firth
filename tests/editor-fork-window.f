\ Optional native window regression; run with firth-editor on a real display or Xvfb.

\ Report an assertion together with the complete captured child output.
: fw-ok ( flag -- )
    0= if
        0 to cli-writer ed-log @ ed-log-length @ type
        s" fork window regression failed" type cr ed-jobs-close 1 sys_exit_group,
    then ;

\ Track the delayed launch after the parent's graphics workers have been active.
variable fw-stage

\ Exercise repeated release and restoration within the same parent session.
variable fw-round

\ Copy live application data while isolating the child's changes.
333 value fw-private

\ Open a hardware window using the child's independent graphics connection.
: fw-child ( -- )
    fdepth 8 = fw-ok fclear fw-private 333 = fw-ok 444 to fw-private
    0 SetConfigFlags 320 240 s" Firth fork window regression child" >path InitWindow
    IsWindowReady fw-ok 30 SetTargetFPS
    12 0 do BeginDrawing $ff665544 ClearBackground EndDrawing loop
    CloseWindow s" child window passed" type cr ;

\ Keep the parent rendering while its child opens, draws, and closes another window.
: fw-frame ( -- )
    fw-stage @ 0= ed-frames @ 60 >= and if
        s" { fw-child }" ed-queue 1 fw-stage ! exit
    then
    ed-frames @ 600 > if 0 fw-ok then
    fw-stage @ 1 = if fw-round @ ed-job-slot 24 + @ 2 = if
        fw-round @ ed-job-slot 16 + @ 0= fw-ok IsWindowReady fw-ok
        ed-buffer ed-length @ s" \ retained editor document" compare 0= fw-ok
        ed-fork-window-state @ 0> fw-ok ed-fork-window-state 8 + @ 0> fw-ok
        1 fw-round +! fw-round @ 3 < if s" drop" ed-queue 0 fw-stage ! exit then
        s" drop 777 = fw-ok fdepth 8 = fw-ok f>s 8 = fw-ok f>s 7 = fw-ok f>s 6 = fw-ok" ed-queue
        2 fw-stage !
    then exit then
    fw-stage @ 2 = if
        s" f>s 5 = fw-ok f>s 4 = fw-ok f>s 3 = fw-ok f>s 2 = fw-ok f>s 1 = fw-ok fw-private 333 = fw-ok 0 to cli-writer ed-log @ ed-log-length @ type bye" ed-queue
        0 editor-frame !
    then ;

s" \ retained editor document" ed-text ['] fw-frame editor-frame !

777 1e 2e 3e 4e 5e 6e 7e 8e editor
