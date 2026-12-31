\ Cooperative window service driven by Linux SIGALRM at native Firth boundaries.

\ Distinguish executable program time from inspector/window time.
variable ed-runtime-active

\ Lower bound of application code eligible for automatic window service.
variable ed-code-floor

\ Address the application bound from the raw signal entry.
ed-code-floor 'DATA @d - constant ed-floor-offset

\ Mark a quiet periodic stop which may resume after one window frame.
variable ed-yield-pending

\ Address the execution flag from the raw signal entry.
ed-runtime-active 'DATA @d - constant ed-active-offset

\ Address the quiet-stop flag from the raw signal entry.
ed-yield-pending 'DATA @d - constant ed-yield-offset

\ Keep the scheduler's signal disposition separate from the debugger's SIGTRAP action.
create ed-timer-action 32 allot

\ Restore the prior SIGALRM disposition when the window closes.
create ed-old-timer-action 32 allot

\ Arm a 100 ms real-time interval, or clear it when closing.
create ed-timer-interval 32 allot

\ Preserve an application's previous interval timer while the editor owns SIGALRM.
create ed-old-timer-interval 32 allot

\ Track whether this process has installed the periodic window service.
variable ed-timer-installed

\ Ignore inspector ticks and foreign code; suspend only a live native Firth instruction.
def ed-timer-signal
    org, r13 rbx mov, r13 |HDROFF| #add,
    r8 'DATA [r13] mov, r8 ed-active-offset #add,
    rcx 0 [r8] mov, rcx rcx test, 1 #jnz, ret,
    r8 'DATA [r13] mov, r8 debug-state-offset #add,
    rcx 16 [r8] mov, rcx rcx test, 1 #jz, ret,
    rcx 168 [rdx] mov,
    r8 'DATA [r13] mov, r8 ed-floor-offset #add, r8 0 [r8] mov,
    rcx r8 cmp, 1 #jae, ret,
    r8 rbx mov, r8 |CODE| |PAGE| * #add,
    rcx r8 cmp, 5 #jae, patch
    r8 'SCRATCH [r13] mov,
    rcx r8 cmp, 1 #jae, ret,
    r8 4096 #add, rcx r8 cmp, 1 #jb, ret,
    resolve
    r8 'DATA [r13] mov, r8 ed-yield-offset #add,
    rcx 1 #mov, 0 [r8] rcx mov,
    offset debug-signal #jmp,

\ Restore the timer and disposition that belonged to the process before opening.
: ed-scheduler-off ( -- )
    ed-timer-installed @ if
        0 ed-old-timer-interval 0 0 0 0 38 sys6 drop
        14 ed-old-timer-action 0 8 sys_sigaction, drop
        0 ed-timer-installed ! 0 ed-runtime-active ! 0 ed-yield-pending !
    then ;

\ Install periodic native pauses without changing the user's saved SIGTRAP context.
: ed-scheduler-on ( -- )
    ed-timer-installed @ if exit then
    ed-code-floor @ 0= if code-origin ed-code-floor ! then
    ['] ed-timer-signal >code ed-timer-action ! $14000004 ed-timer-action 8 + !
    ['] trap-restorer >code ed-timer-action 16 + ! 0 ed-timer-action 24 + !
    14 ed-timer-action ed-old-timer-action 8 sys_sigaction,
    0<> s" cannot install editor SIGALRM service" ?err
    ed-timer-interval 32 erase
    100000 ed-timer-interval 8 + ! 100000 ed-timer-interval 24 + !
    1 ed-timer-installed !
    0 ed-timer-interval ed-old-timer-interval 0 0 0 38 sys6 if
        ed-scheduler-off s" cannot start editor timer" errmsg! -2 throw
    then ;


\ Continue silent trace stops until a watch changes, a breakpoint, or the budget.
: ed-debug-filter ( -- action )
    {: | access :}
    200 debug-cell @ if ed-access-reset 0 ed-yield-pending ! 0 ed-watch-auto ! 0 exit then
    ed-yield-pending @ if 2 exit then
    ed-watch-active @ 0= if 0 exit then
    ed-watch-start @ if
        0 ed-watch-start ! ed-watch-check drop ed-access-prepare -1 exit
    then
    176 debug-cell @ 2 <> if ed-access-reset 0 ed-watch-auto ! 0 exit then
    ed-access-complete to access
    ed-watch-check if ed-watch-hit @ to access then
    access if access ed-watch-hit ! 0 ed-watch-auto !
        s" watched access/change; stopped after the instruction; counters in memory browser" ed-message 0 exit
    then
    ed-watch-auto @ 0= if 0 exit then
    1 ed-watch-steps +!
    ed-watch-steps @ ed-watch-budget @ >= if
        0 ed-watch-auto ! s" watch instruction budget reached; F5 continues" ed-message 0 exit
    then ed-access-prepare -1 ;

