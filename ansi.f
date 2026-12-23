\ Host compatibility for running Firth sources under SwiftForth.
\ Firth immediate words emit code when called by the dispatcher. During the
\ bootstrap SwiftForth interprets primitive bodies, so these need callable,
\ non-immediate adapters. The original ANSI control words remain available to
\ the oracle and to definitions that implement the compiler itself.
[undefined] firth-ansi [if]
-1 constant firth-ansi
0 value bootstrap-library
: bootstrap-output s" firth" ;
: elf-output s" firth-elf" ;
synonym host: :  synonym host; ;
synonym host-tick '  synonym host-bracket-tick [']
synonym <if> if  synonym <else> else  synonym <then> then
synonym <begin> begin  synonym <while> while  synonym <repeat> repeat
synonym <until> until  synonym <again> again
synonym <do> do  synonym <?do> ?do  synonym <loop> loop
synonym <+loop> +loop  synonym <i> i
synonym <case> case  synonym <of> of
synonym <endof> endof  synonym <endcase> endcase
synonym host-immediate immediate
synonym host-exit exit  synonym host-unloop unloop  synonym host-j j

: ansi-assembler-controls
    s" : if postpone if ; : then postpone then ; : else postpone else ;" evaluate
    s" : case postpone case ; : of postpone of ; : endof postpone endof ;" evaluate
    s" : endcase postpone endcase ; : begin postpone begin ;" evaluate
    s" : again postpone again ; : until postpone until ;" evaluate
    s" : while postpone while ; : repeat postpone repeat ;" evaluate
    s" : do postpone do ; : loop postpone loop ; : +loop postpone +loop ;" evaluate ;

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
