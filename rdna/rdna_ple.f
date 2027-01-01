\ Firth port of rdna35/rdna_ple.f.
\ Projected PLE embedding injection, grouped norms, signed-dot gates and
\ dilated convolution. N-gram hashing/gather are separate reusable modules.
\ Temporary kn used by rdna-ple/worker.
0 value rdna-ple/worker$kn

\ Temporary qn used by rdna-ple/worker.
0 value rdna-ple/worker$qn

\ Temporary gated used by rdna-ple/worker.
0 value rdna-ple/worker$gated

\ Temporary normalized used by rdna-ple/worker.
0 value rdna-ple/worker$normalized

\ Temporary conv used by rdna-ple/worker.
0 value rdna-ple/worker$conv

\ Temporary result used by rdna-ple/worker.
0 value rdna-ple/worker$result

\ Temporary gamma used by rdna-ple/worker.
0 value rdna-ple/worker$gamma

\ rdna-ple helper: worker.
: rdna-ple/worker
    {: | l-hidden l-embedding l-set l-key l-value l-nk l-nq l-nc l-cw l-causal l-streams l-work l-width l-flat l-k l-v :}
    ( hidden embedding set key value norm-key norm-query norm-conv conv-weights causal streams work -- result )
    to l-work to l-streams to l-causal to l-cw to l-nc to l-nq to l-nk to l-value to l-key to l-set to l-embedding to l-hidden 0 to l-width 0 to l-flat 0 to l-k 0 to l-v 0 to rdna-ple/worker$kn 0 to rdna-ple/worker$qn 0 to
    rdna-ple/worker$gated 0 to rdna-ple/worker$normalized 0 to rdna-ple/worker$conv 0 to rdna-ple/worker$result 0 to rdna-ple/worker$gamma
    l-value 1 l-set gguf-set-ne to l-width l-width l-streams * to l-flat
    l-flat 4 * l-work work-buffer to l-k l-width 4 * l-work work-buffer to l-v l-flat 4 * l-work work-buffer to rdna-ple/worker$kn
    l-flat 4 * l-work work-buffer to rdna-ple/worker$qn l-flat 4 * l-work work-buffer to rdna-ple/worker$gated l-flat 4 * l-work work-buffer to rdna-ple/worker$normalized
    l-flat 4 * l-work work-buffer to rdna-ple/worker$conv l-flat 4 * l-work work-buffer to rdna-ple/worker$result
    l-key 0 l-set l-embedding l-k gguf-product l-value 0 l-set l-embedding l-v gguf-product
    l-nk l-flat l-set gguf-f32-copy l-work remember-work to rdna-ple/worker$gamma
    nn-rms l-k rdna-ple/worker$gamma rdna-ple/worker$kn l-width l-streams l-width 4 * dup dup 1e-6 op-nn
    l-nq l-flat l-set gguf-f32-copy l-work remember-work to rdna-ple/worker$gamma
    nn-rms l-hidden rdna-ple/worker$gamma rdna-ple/worker$qn l-width l-streams l-width 4 * dup dup 1e-6 op-nn
    ple-gate-code gpu-kernel l-width l-streams ple-gate-layout rdna-ple/worker$kn rdna-ple/worker$qn l-v rdna-ple/worker$gated ple-gate-buffers
    ['] ple-gate-run catch >r ple-gate-unbind r> throw
    l-nc l-flat l-set gguf-f32-copy l-work remember-work to rdna-ple/worker$gamma
    nn-rms rdna-ple/worker$gated rdna-ple/worker$gamma rdna-ple/worker$normalized l-width l-streams l-width 4 * dup dup 1e-6 op-nn
    l-cw l-flat l-causal causal-taps * l-set gguf-f32-copy l-work remember-work to rdna-ple/worker$gamma
    rdna-ple/worker$normalized rdna-ple/worker$gamma rdna-ple/worker$conv l-causal causal-step
    tensor-add rdna-ple/worker$gated rdna-ple/worker$conv rdna-ple/worker$result l-flat op-binary tensor-add l-hidden rdna-ple/worker$result rdna-ple/worker$result l-flat op-binary
    rdna-ple/worker$result l-work work-keep ;

\ rdna-ple helper: ple inject.
: ple-inject
    {: | l-hidden l-embedding l-set l-key l-value l-nk l-nq l-nc l-cw l-causal l-streams l-width l-flat l-embedding-width :}
    ( hidden embedding set key value norm-key norm-query norm-conv conv-weights causal streams -- result )
    to l-streams to l-causal to l-cw to l-nc to l-nq to l-nk to l-value to l-key to l-set to l-embedding to l-hidden 0 to l-width 0 to l-flat 0 to l-embedding-width
    l-value 1 l-set gguf-set-ne to l-width l-value 0 l-set gguf-set-ne to l-embedding-width
    l-streams 1 9 within 0= s" unsupported PLE stream count" ?err l-width l-streams * to l-flat
    l-key 2 l-set gguf-rank? l-value 2 l-set gguf-rank? l-cw 2 l-set gguf-rank?
    l-cw 0 l-set gguf-set-ne 4 <> l-cw 1 l-set gguf-set-ne l-flat <> or s" PLE convolution weight geometry" ?err
    l-key 0 l-set gguf-set-ne l-embedding-width <> l-key 1 l-set gguf-set-ne l-flat <> or s" PLE projection geometry" ?err
    l-causal causal-channels l-flat <> l-causal causal-dilation 3 <> or l-causal causal-taps 4 <> or l-causal causal-silu? 0= or
    s" PLE convolution profile mismatch" ?err
    l-hidden l-flat 4 * false tensor-buffer-check l-embedding l-embedding-width 4 * false tensor-buffer-check
    l-hidden l-embedding l-set l-key l-value l-nk l-nq l-nc l-cw l-causal l-streams 20 work-create ['] rdna-ple/worker work-run ;

