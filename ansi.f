
\ Host compatibility for running Firth sources under SwiftForth.
\ Firth immediate words emit code when called by the dispatcher. During the
\ bootstrap SwiftForth interprets primitive bodies, so these need callable,
\ non-immediate adapters. The original ANSI control words remain available to
\ the oracle and to definitions that implement the compiler itself.
[undefined] firth-ansi [if]

\ Set the firth-ansi constant.
-1 constant firth-ansi

\ Suppress the standalone bootstrap program when loaded as a library.
0 value bootstrap-library

\ Select the normal build destination.
: bootstrap-output s" firth" ;

\ Select the dynamic ELF proof destination.
: elf-output s" firth-elf" ;

\ Use : as the host implementation of host:.
synonym host: :

\ Use ; as the host implementation of host;.
synonym host; ;

\ Use ' as the host implementation of host-tick.
synonym host-tick '

\ Use ['] as the host implementation of host-bracket-tick.
synonym host-bracket-tick [']

\ Use if as the host implementation of <if>.
synonym <if> if

\ Use else as the host implementation of <else>.
synonym <else> else

\ Use then as the host implementation of <then>.
synonym <then> then

\ Use begin as the host implementation of <begin>.
synonym <begin> begin

\ Use while as the host implementation of <while>.
synonym <while> while

\ Use repeat as the host implementation of <repeat>.
synonym <repeat> repeat

\ Use until as the host implementation of <until>.
synonym <until> until

\ Use again as the host implementation of <again>.
synonym <again> again

\ Use do as the host implementation of <do>.
synonym <do> do

\ Use ?do as the host implementation of <?do>.
synonym <?do> ?do

\ Use loop as the host implementation of <loop>.
synonym <loop> loop

\ Use +loop as the host implementation of <+loop>.
synonym <+loop> +loop

\ Use i as the host implementation of <i>.
synonym <i> i

\ Use case as the host implementation of <case>.
synonym <case> case

\ Use of as the host implementation of <of>.
synonym <of> of

\ Use endof as the host implementation of <endof>.
synonym <endof> endof

\ Use endcase as the host implementation of <endcase>.
synonym <endcase> endcase

\ Use immediate as the host implementation of host-immediate.
synonym host-immediate immediate

\ Use exit as the host implementation of host-exit.
synonym host-exit exit

\ Use unloop as the host implementation of host-unloop.
synonym host-unloop unloop

\ Use j as the host implementation of host-j.
synonym host-j j

\ Install callable adapters for the assembler control words.
: ansi-assembler-controls
    s" : if postpone if ; : then postpone then ; : else postpone else ;" evaluate
    s" : case postpone case ; : of postpone of ; : endof postpone endof ;" evaluate
    s" : endcase postpone endcase ; : begin postpone begin ;" evaluate
    s" : again postpone again ; : until postpone until ;" evaluate
    s" : while postpone while ; : repeat postpone repeat ;" evaluate
    s" : do postpone do ; : loop postpone loop ; : +loop postpone +loop ;" evaluate ;

\ Restore the saved ANSI host control words.
: ansi-host-controls
    s" synonym exit host-exit synonym unloop host-unloop synonym j host-j" evaluate
    s" synonym ' host-tick synonym ['] host-bracket-tick" evaluate
    s" synonym if <if> synonym else <else> synonym then <then>" evaluate
    s" synonym begin <begin> synonym while <while> synonym repeat <repeat>" evaluate
    s" synonym until <until> synonym again <again>" evaluate
    s" synonym do <do> synonym ?do <?do> synonym loop <loop>" evaluate
    s" synonym +loop <+loop> synonym i <i>" evaluate
    s" synonym case <case> synonym of <of> synonym endof <endof>" evaluate
    s" synonym endcase <endcase> synonym immediate host-immediate" evaluate ;
[then]

