\ Deterministic window/session fixtures for safe-boundary chat integration.

\ Count repaints without opening a display or executing a model.
variable ec-frames

\ Request cancellation through the synthetic window's key state.
variable ec-cancel

\ Select a synthetic backend exception.
variable ec-failure

\ Count calls to the application's original service hook.
variable ec-services

\ Supply the session progress counter used by the editor status text.
variable rdna-session/generated

\ Supply a caller-owned cancellation callback.
defer chat-service

\ Count application service calls without cancelling.
: ec-service ( -- cancel? ) 1 ec-services +! false ;

['] ec-service is chat-service

\ Simulate a synchronous string reply with a safe service boundary.
: chat ( prompt bytes -- reply bytes )
    2drop chat-service if s" cancelled" exit then
    ec-failure @ if -777 throw then s" reply" ;

\ Require an empty drawing workspace while model floats remain preserved outside it.
: ed-paint ( -- ) ed-runtime-active @ 0= require fdepth 0= require 1 ec-frames +! ;

\ Return the synthetic cancellation key state.
: IsKeyPressed ( key -- pressed? ) drop ec-cancel @ ;

\ Keep the fixture window open.
: WindowShouldClose ( -- flag ) false ;

\ Supply an empty character event queue.
: GetCharPressed ( -- codepoint ) 0 ;

\ Supply an empty key event queue.
: GetKeyPressed ( -- key ) 0 ;

