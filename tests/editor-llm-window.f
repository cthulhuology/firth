\ Optional display/model smoke test; opens and closes the combined editor automatically.

\ Track completion of a real string chat request executed through the REPL queue.
variable ew-chat-done

\ Prevent submitting another command before the first turn completes.
variable ew-chat-stage

\ Report failures through stderr before terminating all model/window workers.
: ew-chat-ok ( flag -- )
    0= if s" editor chat window regression failed" diagnostic 1 sys_exit_group, then ;

\ Use the selected local model through the same Firth interface as a typed REPL command.
: ew-chat-turn ( -- )
    64 to chat-context 8 to chat-max-new llama3.2
    ed-frames @ >r s" Say hello in three words." chat
    ed-frames @ r> > ew-chat-ok 2dup s" Hello there!" compare 0= ew-chat-ok
    type cr 1 ew-chat-done ! ;

\ Keep drawing until the queued request has completed, then close with the model still open.
: ew-chat-frame ( -- )
    ed-frames @ 300 > if false ew-chat-ok then
    ew-chat-stage @ 0= ed-frames @ 3 >= and if
        s" ew-chat-turn" ed-queue 1 ew-chat-stage ! exit then
    ew-chat-done @ if IsWindowReady ew-chat-ok s" bye" ed-queue 0 editor-frame ! then ;

s" chat" dev-find ed-browse ['] ew-chat-frame editor-frame !

editor

