\ Optional GGUF -> RDNA runtime bridge. Load ggml-types/gguf and rdna-hsa
\ first. No mapping implementation here: reuse SwiftForth/gguf's validated map.
\ One mapping/context, serial dispatch. Close in this order: unbind/free tensor
\ views, gguf-gpu-close, gpu-close, gguf-close. Staged allocations are independent.

\ registered owner.
variable registered-owner

\ A registered GPU allocation belongs to the current process.
registered-owner cell volatile

\ retained.
variable retained

\ Registration borrows cannot survive a saved process.
retained cell volatile

\ register mapping.
: register-mapping ( -- )
   gguf-retain true retained !
   gguf-mapping gpu-lock registered-owner ! ;

\ Copy a validated tensor into a new owned GPU input. Returned handle belongs
\ to the caller; it survives gguf-close. This is the baseline fallback path.

\ gguf gpu stage.
: gguf-gpu-stage ( tensor-index -- handle )
   gguf-tensor-span gpu-buffer {: source handle :}
   source handle gpu-host move handle ;

\ Register the owning map once, preserving ROCr's returned GPU alias. Failure
\ releases the borrow and leaves staging available; it never unmaps the file.

\ gguf gpu open.
: gguf-gpu-open ( -- )
   retained @ s" GGUF GPU mapping already registered" ?err
   ['] register-mapping catch ?dup if
      >r retained @ if gguf-release false retained ! then r> throw
   then ;

\ Return a checked raw-byte GPU view for any validated on-disk tensor type.
\ Kernel-specific code still checks type and layout before using that view.

\ gguf gpu view.
: gguf-gpu-view ( tensor-index -- handle )
   retained @ 0= s" GGUF GPU mapping is not registered" ?err
   gguf-tensor-span gguf-mapping drop {: source bytes base :}
   registered-owner @ source base - bytes gpu-view ;

\ Unlock before releasing the GGUF borrow. A bound/live child causes gpu-free
\ to refuse this close; the mapping remains retained so the caller can retry.

\ gguf gpu close.
: gguf-gpu-close ( -- )
   registered-owner @ ?dup if gpu-free 0 registered-owner ! then
   retained @ if gguf-release false retained ! then ;

