\ Firth port of rdna35/rdna_work.f.
\ Fixed host frames track logical GPU temporary lifetimes. No host allocation.
\ Scoped GPU temporary ownership for serial composed operations. Handles are
\ released in reverse creation order, so child views precede their parents.
\ frame limit.
16 constant rdna-work/frame-limit

\ frame.
1026 cells constant rdna-work//frame

\ Storage for frames.
create rdna-work/frames rdna-work/frame-limit rdna-work//frame * allot
rdna-work/frames here over - volatile

\ Storage for frame depth.
variable rdna-work/frame-depth

\ Discard process-local runtime state in saved images.
rdna-work/frame-depth cell volatile

\ rdna-work helper: slot.
: rdna-work/slot
    ( work index -- a ) 2 + cells + ;

\ rdna-work helper: capacity?.
: rdna-work/capacity?
    dup @ over cell+ @ <= s" GPU work scope is full" ?err drop ;

\ rdna-work helper: remember.
: rdna-work/remember
    {: | l-handle l-work :}
    ( handle work -- handle )
    to l-work to l-handle l-handle l-work l-work cell+ @ rdna-work/slot ! 1 l-work cell+ +! l-handle ;

\ rdna-work helper: work create.
: work-create
    ( capacity -- work )
    dup 1 1025 within 0= s" invalid GPU work capacity" ?err
    rdna-work/frame-depth @ rdna-work/frame-limit >= s" GPU work nesting capacity" ?err
    rdna-work/frame-depth @ rdna-work//frame * rdna-work/frames + dup rdna-work//frame erase tuck !
    1 rdna-work/frame-depth +! ;

\ rdna-work helper: remember work.
: remember-work
    ( handle work -- handle ) dup rdna-work/capacity? rdna-work/remember ;

\ rdna-work helper: work buffer.
: work-buffer
    ( bytes work -- handle )
    dup rdna-work/capacity? >r gpu-buffer r> rdna-work/remember ;

\ rdna-work helper: work view.
: work-view
    ( parent offset bytes work -- handle )
    dup rdna-work/capacity? >r gpu-view r> rdna-work/remember ;

\ rdna-work helper: work keep.
: work-keep
    {: | l-handle l-work :}
    ( handle work -- handle )
    to l-work to l-handle l-work cell+ @ 0 ?do l-work i rdna-work/slot @ l-handle = if 0 l-work i rdna-work/slot ! l-handle unloop exit then loop
    true s" kept handle does not belong to GPU work scope" ?err l-handle ;

\ rdna-work helper: work close.
: work-close
    ( work -- )
    rdna-work/frame-depth @ 0= s" GPU work nesting underflow" ?err
    dup rdna-work/frames - rdna-work//frame / rdna-work/frame-depth @ 1- <> s" GPU work order" ?err
    dup cell+ @ begin dup while 1- 2dup rdna-work/slot @ ?dup if gpu-free then repeat drop
    drop -1 rdna-work/frame-depth +! ;

\ The callback consumes work, creates temporaries through it, and detaches
\ final owned outputs only after every GPU operation succeeds. Errors unwind.
\ rdna-work helper: work run.
: work-run
    ( work callback -- i*x ) over >r catch r> work-close throw ;

