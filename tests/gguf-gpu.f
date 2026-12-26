\ Optional gfx1151 handoff test. Run in firth-gguf-rdna after tests/gguf.f.
\ Copy each validated F32 tensor value through a native GPU multiply kernel.

\ Remember the source view and output allocation for lifetime checks.
variable handoff-source

\ Keep a completed output allocation until validation has read every value.
variable handoff-output

\ Emit a bounded F32 doubling kernel using the existing shared RDNA emitter.
: handoff-kernel ( -- elf bytes )
    reset-code
    4 0 0 s-load-b64, 6 0 8 s-load-b64, wait-scalar,
    16 99 s-literal,
    17 2 133 s-shl, 1 17 0 37 vop2,
    16 1 v-index-below, 30 wave-mask,
    2 130 1 24 vop2,
    3 2 6 0 global-load-b32, wait-loads,
    4 $40000000 v-literal,
    3 3 4 rdna-fmul,
    2 3 4 0 global-store-b32,
    30 wave-restore, wait-stores, endpgm,
    elf-defaults 8 elf-vgprs !
    code@ 128 make-code-object ;

\ Dispatch once and compare each returned value with an independent CPU value.
: handoff-check ( -- )
    396 gpu-buffer handoff-output !
    handoff-output @ 0 gpu-bind handoff-source @ 8 gpu-bind
    handoff-kernel gpu-kernel 128 1 gpu-dispatch
    handoff-output @ gpu-host drop
    99 0 do dup i 4 * + sf@ i 2* s>f f= test-assert loop drop
    0 gpu-unbind 8 gpu-unbind ;

\ Require a retained mapping to stay live until all GPU child views close.
: handoff-close-map ( -- )
    gguf-close ;

\ Require an owning registration to stay live until its child views close.
: handoff-close-owner ( -- )
    gguf-gpu-close ;

\ Exercise independent staging and a retained zero-copy tensor view.
: gguf-handoff-regressions ( -- )
    init-fixture save-fixture open-fixture
    128 gpu-context-open
    0 gguf-gpu-stage handoff-source !
    gguf-close handoff-check gpu-close
    open-fixture 128 gpu-context-open gguf-gpu-open
    0 gguf-gpu-view handoff-source !
    ['] handoff-close-map test-reject
    ['] handoff-close-owner test-reject
    handoff-check handoff-source @ gpu-free
    gguf-gpu-close gpu-close gguf-close
    ." gguf GPU staging, retained views, and lifetime checks passed" cr ;

gguf-handoff-regressions

