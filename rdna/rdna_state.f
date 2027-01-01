\ Firth port of rdna35/rdna_state.f.
\ Owned recurrent histories and compiled kernels. All calls use the serial
\ 128-byte HSA context; close/free rejects live views through the handle API.
\ conv magic.
$53544331 constant rdna-state/conv-magic

\ delta magic.
$53544431 constant rdna-state/delta-magic

\ record.
10 cells constant rdna-state//record

\ rdna-state helper: field.
: rdna-state/field
    cells + ;

\ rdna-state helper: copy code.
: rdna-state/copy-code
    {: | l-a l-n l-dest :}
    ( a n -- pointer n )
    to l-n to l-a 0 to l-dest l-n allocate throw to l-dest l-a l-dest l-n move l-dest l-n ;

\ rdna-state helper: checked.
: rdna-state/checked
    ( record magic -- record ) over @ <> s" invalid recurrent state record" ?err ;

\ rdna-state helper: release code.
: rdna-state/release-code
    dup 7 rdna-state/field @ free throw free throw ;

\ rdna-state helper: cleanup.
: rdna-state/cleanup
    ( record -- )
    dup 5 rdna-state/field @ ?dup if gpu-free then
    dup 7 rdna-state/field @ ?dup if free throw then free throw ;

\ rdna-state helper: allocate history.
: rdna-state/allocate-history
    ( record -- )
    dup 4 rdna-state/field @ gpu-buffer over 5 rdna-state/field ! 5 rdna-state/field @ gpu-host 0 fill ;

\ rdna-state helper: build causal.
: rdna-state/build-causal
    {: | l-record :}
    ( record -- )
    to l-record l-record 2 rdna-state/field @ l-record 3 rdna-state/field @ l-record 9 rdna-state/field @ conv-code rdna-state/copy-code
    l-record 8 rdna-state/field ! l-record 7 rdna-state/field ! l-record rdna-state/allocate-history ;

\ rdna-state helper: build recurrent.
: rdna-state/build-recurrent
    {: | l-record :}
    ( record -- )
    to l-record l-record 1 rdna-state/field @ l-record 2 rdna-state/field @ delta-code rdna-state/copy-code
    l-record 8 rdna-state/field ! l-record 7 rdna-state/field ! l-record rdna-state/allocate-history ;

\ rdna-state helper: attempt.
: rdna-state/attempt
    {: | l-record l-xt l-error :}
    ( record xt -- record )
    to l-xt to l-record 0 to l-error l-record l-xt catch ?dup if to l-error drop l-record rdna-state/cleanup l-error throw then l-record ;

\ Fields: magic,C/D,K/Hk,dilation/Hv,history bytes,buffer,steps,ELF,size,silu.
\ rdna-state helper: causal create.
: causal-create
    {: | l-channels l-taps l-dilation l-silu l-record l-bytes :}
    ( channels taps dilation silu? -- state )
    to l-silu to l-dilation to l-taps to l-channels 0 to l-record 0 to l-bytes
    l-taps l-dilation l-silu conv-select l-channels conv-layout
    l-taps 1- l-dilation * 4 * l-channels swap tensor-byte-product to l-bytes
    rdna-state//record allocate throw dup rdna-state//record erase to l-record
    rdna-state/conv-magic l-record ! l-channels l-record 1 rdna-state/field ! l-taps l-record 2 rdna-state/field ! l-dilation l-record 3 rdna-state/field ! l-bytes l-record 4 rdna-state/field !
    l-silu l-record 9 rdna-state/field ! l-record ['] rdna-state/build-causal rdna-state/attempt ;

\ rdna-state helper: causal history.
: causal-history
    ( state -- handle ) rdna-state/conv-magic rdna-state/checked 5 rdna-state/field @ ;

\ rdna-state helper: causal channels.
: causal-channels
    ( state -- n ) rdna-state/conv-magic rdna-state/checked 1 rdna-state/field @ ;

\ rdna-state helper: causal taps.
: causal-taps
    ( state -- n ) rdna-state/conv-magic rdna-state/checked 2 rdna-state/field @ ;

\ rdna-state helper: causal dilation.
: causal-dilation
    ( state -- n ) rdna-state/conv-magic rdna-state/checked 3 rdna-state/field @ ;

\ rdna-state helper: causal silu?.
: causal-silu?
    ( state -- flag ) rdna-state/conv-magic rdna-state/checked 9 rdna-state/field @ ;

\ rdna-state helper: causal steps.
: causal-steps
    ( state -- count ) rdna-state/conv-magic rdna-state/checked 6 rdna-state/field @ ;

\ rdna-state helper: causal reset.
: causal-reset
    ( state -- ) rdna-state/conv-magic rdna-state/checked dup causal-history gpu-host 0 fill 0 swap 6 rdna-state/field ! ;

\ rdna-state helper: causal step.
: causal-step
    {: | l-input l-weights l-output l-record :}
    ( input weights output state -- )
    to l-record to l-output to l-weights to l-input l-record rdna-state/conv-magic rdna-state/checked drop
    l-record 2 rdna-state/field @ l-record 3 rdna-state/field @ l-record 9 rdna-state/field @ conv-select
    l-record 7 rdna-state/field @ l-record 8 rdna-state/field @ gpu-kernel l-record 1 rdna-state/field @ conv-layout
    l-input l-weights l-record causal-history l-output conv-buffers
    ['] conv-run catch >r conv-unbind r> throw 1 l-record 6 rdna-state/field +! ;

\ rdna-state helper: causal close.
: causal-close
    ( state -- ) rdna-state/conv-magic rdna-state/checked dup causal-history gpu-free rdna-state/release-code ;

\ rdna-state helper: recurrent create.
: recurrent-create
    {: | l-dim l-hk l-hv l-record l-bytes :}
    ( dimension QK-heads value-heads -- state )
    to l-hv to l-hk to l-dim 0 to l-record 0 to l-bytes
    l-dim l-hk delta-select l-dim l-hk l-hv delta-layout l-dim l-hv * l-dim 4 * tensor-byte-product to l-bytes
    rdna-state//record allocate throw dup rdna-state//record erase to l-record
    rdna-state/delta-magic l-record ! l-dim l-record 1 rdna-state/field ! l-hk l-record 2 rdna-state/field ! l-hv l-record 3 rdna-state/field ! l-bytes l-record 4 rdna-state/field !
    l-record ['] rdna-state/build-recurrent rdna-state/attempt ;

\ rdna-state helper: recurrent buffer.
: recurrent-buffer
    ( state -- handle ) rdna-state/delta-magic rdna-state/checked 5 rdna-state/field @ ;

\ rdna-state helper: recurrent width.
: recurrent-width
    ( state -- n ) rdna-state/delta-magic rdna-state/checked 1 rdna-state/field @ ;

\ rdna-state helper: recurrent key heads.
: recurrent-key-heads
    ( state -- n ) rdna-state/delta-magic rdna-state/checked 2 rdna-state/field @ ;

\ rdna-state helper: recurrent value heads.
: recurrent-value-heads
    ( state -- n ) rdna-state/delta-magic rdna-state/checked 3 rdna-state/field @ ;

\ rdna-state helper: recurrent steps.
: recurrent-steps
    ( state -- count ) rdna-state/delta-magic rdna-state/checked 6 rdna-state/field @ ;

\ rdna-state helper: recurrent reset.
: recurrent-reset
    ( state -- ) rdna-state/delta-magic rdna-state/checked dup recurrent-buffer gpu-host 0 fill 0 swap 6 rdna-state/field ! ;

\ rdna-state helper: recurrent step.
: recurrent-step
    {: | l-q l-k l-v l-gate l-beta l-output l-record :}
    ( Q K V log-decay beta output state -- )
    to l-record to l-output to l-beta to l-gate to l-v to l-k to l-q l-record rdna-state/delta-magic rdna-state/checked drop
    l-record 1 rdna-state/field @ l-record 2 rdna-state/field @ delta-select
    l-record 7 rdna-state/field @ l-record 8 rdna-state/field @ gpu-kernel
    l-record 1 rdna-state/field @ l-record 2 rdna-state/field @ l-record 3 rdna-state/field @ delta-layout
    l-q l-k l-v l-gate l-beta l-record recurrent-buffer l-output delta-buffers
    ['] delta-run catch >r delta-unbind r> throw 1 l-record 6 rdna-state/field +! ;

\ rdna-state helper: recurrent close.
: recurrent-close
    ( state -- ) rdna-state/delta-magic rdna-state/checked dup recurrent-buffer gpu-free rdna-state/release-code ;

\ Checkpoints are independent CPU copies. They restore the same live owner,
\ including its logical position; buffer generation prevents cross-owner use.
\ rdna-state helper: state checkpoint.
: state-checkpoint
    {: | l-record l-snap l-bytes :}
    ( state -- checkpoint )
    to l-record 0 to l-snap 0 to l-bytes
    l-record @ dup rdna-state/conv-magic = swap rdna-state/delta-magic = or 0= s" invalid checkpoint owner" ?err
    l-record 4 rdna-state/field @ to l-bytes l-bytes 5 cells + allocate throw to l-snap
    $53534e31 l-snap ! l-record l-snap cell+ ! l-record 5 rdna-state/field @ l-snap 2 rdna-state/field !
    l-bytes l-snap 3 rdna-state/field ! l-record 6 rdna-state/field @ l-snap 4 rdna-state/field !
    l-record 5 rdna-state/field @ gpu-host drop l-snap 5 cells + l-bytes move l-snap ;

\ rdna-state helper: state restore.
: state-restore
    {: | l-snap l-record :}
    ( checkpoint state -- )
    to l-record to l-snap
    l-snap @ $53534e31 <> l-snap cell+ @ l-record <> or s" checkpoint owner mismatch" ?err
    l-record 5 rdna-state/field @ l-snap 2 rdna-state/field @ <> l-record 4 rdna-state/field @ l-snap 3 rdna-state/field @ <> or s" stale checkpoint" ?err
    l-snap 5 cells + l-record 5 rdna-state/field @ gpu-host drop l-snap 3 rdna-state/field @ move
    l-snap 4 rdna-state/field @ l-record 6 rdna-state/field ! ;

\ rdna-state helper: state checkpoint matches?.
: state-checkpoint-matches?
    {: | l-snap l-record :}
    ( checkpoint state -- flag )
    to l-record to l-snap
    l-snap @ $53534e31 <> l-snap cell+ @ l-record <> or s" checkpoint owner mismatch" ?err
    l-snap 2 rdna-state/field @ l-record 5 rdna-state/field @ <> if false exit then
    l-snap 4 rdna-state/field @ l-record 6 rdna-state/field @ <> if false exit then
    l-snap 5 cells + l-snap 3 rdna-state/field @ l-record 5 rdna-state/field @ gpu-host compare 0= ;

\ rdna-state helper: state checkpoint close.
: state-checkpoint-close
    ( checkpoint -- )
    dup @ $53534e31 <> s" invalid checkpoint" ?err dup 0 swap ! free throw ;

