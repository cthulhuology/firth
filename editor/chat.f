\ Keep synchronous string chat visibly active without reentering its model/session.

\ Retain the string adapter selected before editor integration across image rebuilds.
s" chat" image-xt constant ed-chat/string-chat

\ Address the deferred service slot so user cancellation callbacks can be chained.
: ed-chat/service-offset ( -- offset ) s" chat-service" name>xt find-off ;

\ Preserve the application's service callback during one editor chat call.
variable ed-chat/previous-service

\ Keep integration state out of saved images.
ed-chat/previous-service cell volatile

\ Remember whether this adapter currently owns window service.
variable ed-chat/active

\ A saved image has no active chat/window integration.
ed-chat/active cell volatile

\ Restore the native scheduler flag after manual window service ends.
variable ed-chat/previous-runtime

\ Saved images start outside any manually serviced inference turn.
ed-chat/previous-runtime cell volatile

\ Keep a sticky cancellation request until the current turn finishes.
variable ed-chat/cancelled

\ Forget process-local cancellation requests when saving.
ed-chat/cancelled cell volatile

\ Distinguish initial model preparation from token generation.
variable ed-chat/generating

\ Throttle inspection frames without occupying the model's floating stack.
create ed-chat/clock 16 allot

\ Store the last inspection time in monotonic milliseconds.
variable ed-chat/last-frame

\ Preserve all eight x87 registers around window rendering.
create ed-chat/floating 112 allot

\ Locate the saved floating environment from native code.
ed-chat/floating 'DATA @d - constant ed-chat/float-offset

\ Return a monotonic millisecond tick independent of the wall clock.
: ed-chat/ticks ( -- n )
    1 ed-chat/clock clock_gettime throw
    ed-chat/clock @ 1000 * ed-chat/clock 8 + @ 1000000 / + ;

\ Draw progress and poll cancellation; do not execute editor commands during inference.
: ed-chat/paint ( -- )
    ed-chat/generating @ if
        ed-panel ed-format s" Chat: " type rdna-session/generated @ .
        s" tokens; Escape/F6 cancels" type ed-formatted ed-message
    else s" Chat: loading/preparing model; cancellation is checked at safe boundaries" ed-message then
    ed-paint editor-frame @ ?dup if execute then
    KEY_ESCAPE IsKeyPressed KEY_F6 IsKeyPressed or WindowShouldClose or if
        1 ed-chat/cancelled ! then
    begin GetCharPressed while repeat
    begin GetKeyPressed while repeat ;

\ Catch rendering failures before the native wrapper restores the model's floats.
: ed-chat/paint-catch ( -- error ) ['] ed-chat/paint catch ;

\ Render with an empty x87 workspace and restore model state on success or failure.
def ed-chat/frame
    rcx 'DATA [r13] mov, rcx ed-chat/float-offset #add, 0 [rcx] fnsave,
    offset ed-chat/paint-catch #call,
    rcx 'DATA [r13] mov, rcx ed-chat/float-offset #add, 0 [rcx] frstor,
    offset throw #jmp,

\ Chain caller cancellation and service the window at safe session boundaries.
: ed-chat/service ( -- cancel? )
    1 ed-chat/generating !
    ed-chat/previous-service @ execute if 1 ed-chat/cancelled ! then
    ed-chat/ticks ed-chat/last-frame @ - 33 >= if
        ed-chat/ticks ed-chat/last-frame ! ed-chat/frame then
    ed-chat/cancelled @ ;

\ Install a temporary UI service while keeping user callbacks and timer state intact.
: ed-chat/begin ( -- )
    ed-chat/active @ s" editor chat is already running" ?err
    ed-chat/service-offset @d ed-chat/previous-service !
    ed-runtime-active @ ed-chat/previous-runtime ! 0 ed-runtime-active !
    1 ed-chat/active ! 0 ed-chat/generating ! 0 ed-chat/cancelled ! 0 ed-chat/last-frame !
    ['] ed-chat/service ed-chat/service-offset store-off
    ed-chat/frame ;

\ Restore the caller's callback even when model loading, inference or painting fails.
: ed-chat/end ( -- )
    ed-chat/previous-service @ ed-chat/service-offset store-off
    0 ed-chat/active ! ed-chat/previous-runtime @ ed-runtime-active !
    ed-chat/cancelled @ if s" Chat cancelled; use chat-reset before the next turn."
    else s" Chat finished." then ed-message ;

\ Begin UI service inside the same catch frame as model loading and generation.
: ed-chat/turn ( prompt bytes -- reply bytes )
    ed-chat/begin ed-chat/string-chat execute ;

\ Return the same borrowed reply while keeping an open editor responsive during generation.
: chat ( prompt bytes -- reply bytes )
    ed-opened @ 0= if ed-chat/string-chat execute exit then
    ed-chat/active @ s" editor chat is already running" ?err
    ['] ed-chat/turn catch ed-chat/active @ if ed-chat/end then
    dup if s" Chat failed; see transcript diagnostic." ed-message then throw ;

