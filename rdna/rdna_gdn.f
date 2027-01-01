\ Firth port of rdna35/rdna_gdn.f.
\ One projected-token GDN block. Projection matrices remain caller policy;
\ this composes causal conv, model-specific normalization, controls, recurrence,
\ weighted RMS and sigmoid output gate using reusable native kernels.
\ rdna-gdn helper: disjoint state.
: rdna-gdn/disjoint-state
    {: | l-input l-causal l-recurrent :}
    ( input causal recurrent -- )
    to l-recurrent to l-causal to l-input l-input l-causal causal-history tensor-disjoint l-input l-recurrent recurrent-buffer tensor-disjoint ;

\ Storage for epsilon.
create rdna-gdn/epsilon 4 allot $358637bd rdna-gdn/epsilon l!

\ Temporary conv used by rdna-gdn/worker.
0 value rdna-gdn/worker$conv

\ Temporary q used by rdna-gdn/worker.
0 value rdna-gdn/worker$q

\ Temporary k used by rdna-gdn/worker.
0 value rdna-gdn/worker$k

\ Temporary v used by rdna-gdn/worker.
0 value rdna-gdn/worker$v

\ Temporary qn used by rdna-gdn/worker.
0 value rdna-gdn/worker$qn

\ Temporary kn used by rdna-gdn/worker.
0 value rdna-gdn/worker$kn

\ Temporary scale used by rdna-gdn/worker.
0 value rdna-gdn/worker$scale

\ Temporary gates used by rdna-gdn/worker.
0 value rdna-gdn/worker$gates

\ Temporary betas used by rdna-gdn/worker.
0 value rdna-gdn/worker$betas

\ Temporary biased used by rdna-gdn/worker.
0 value rdna-gdn/worker$biased

\ Temporary soft used by rdna-gdn/worker.
0 value rdna-gdn/worker$soft

\ Temporary raw used by rdna-gdn/worker.
0 value rdna-gdn/worker$raw

\ Temporary normalized used by rdna-gdn/worker.
0 value rdna-gdn/worker$normalized

\ Temporary zg used by rdna-gdn/worker.
0 value rdna-gdn/worker$zg

\ rdna-gdn helper: worker.
: rdna-gdn/worker
    {: | l-qkv l-z l-alpha l-beta l-dt l-a l-weights l-gamma l-causal l-recurrent l-result l-work l-d l-hk l-hv l-c :}
    ( QKV Z alpha beta dt A weights gamma causal recurrent result work -- )
    to l-work to l-result to l-recurrent to l-causal to l-gamma to l-weights to l-a to l-dt to l-beta to l-alpha to l-z to l-qkv 0 to l-d 0 to l-hk 0 to l-hv 0 to l-c 0 to rdna-gdn/worker$conv 0 to rdna-gdn/worker$q 0 to
    rdna-gdn/worker$k 0 to rdna-gdn/worker$v 0 to rdna-gdn/worker$qn 0 to rdna-gdn/worker$kn 0 to rdna-gdn/worker$scale 0 to rdna-gdn/worker$gates 0 to rdna-gdn/worker$betas 0 to rdna-gdn/worker$biased 0 to rdna-gdn/worker$soft
    0 to rdna-gdn/worker$raw 0 to rdna-gdn/worker$normalized 0 to rdna-gdn/worker$zg
    l-recurrent recurrent-width to l-d l-recurrent recurrent-key-heads to l-hk l-recurrent recurrent-value-heads to l-hv
    l-hk 2* l-hv + l-d * to l-c
    l-c 4 * l-work work-buffer to rdna-gdn/worker$conv l-d l-hk * 4 * l-work work-buffer to rdna-gdn/worker$qn l-d l-hk * 4 * l-work work-buffer to rdna-gdn/worker$kn
    l-d 4 * l-work work-buffer to rdna-gdn/worker$scale l-hv 4 * l-work work-buffer to rdna-gdn/worker$gates l-hv 4 * l-work work-buffer to rdna-gdn/worker$betas
    l-hv 4 * l-work work-buffer to rdna-gdn/worker$biased l-hv 4 * l-work work-buffer to rdna-gdn/worker$soft
    l-d l-hv * 4 * l-work work-buffer to rdna-gdn/worker$raw l-d l-hv * 4 * l-work work-buffer to rdna-gdn/worker$normalized l-d l-hv * 4 * l-work work-buffer to rdna-gdn/worker$zg
    rdna-gdn/worker$scale gpu-host drop l-d 0 do 1e0 l-d s>f fsqrt f/ dup i 4 * + sf! loop drop
    rdna-gdn/worker$conv 0 l-d l-hk * 4 * l-work work-view to rdna-gdn/worker$q
    rdna-gdn/worker$conv l-d l-hk * 4 * l-d l-hk * 4 * l-work work-view to rdna-gdn/worker$k
    rdna-gdn/worker$conv l-d l-hk * 8 * l-d l-hv * 4 * l-work work-view to rdna-gdn/worker$v
    l-qkv l-weights rdna-gdn/worker$conv l-causal causal-step
    rdna-gdn/worker$q rdna-gdn/worker$qn rdna-gdn/worker$scale l-d l-hk rdna-gdn/epsilon sf@ op-gdn-normalize rdna-gdn/worker$k rdna-gdn/worker$kn rdna-gdn/worker$scale l-d l-hk rdna-gdn/epsilon sf@ op-gdn-normalize
    nn-sigmoid l-beta 0 rdna-gdn/worker$betas l-hv 1 l-hv 4 * 0 l-hv 4 * rdna-gdn/epsilon sf@ op-nn
    tensor-add l-alpha l-dt rdna-gdn/worker$biased l-hv op-binary
    nn-softplus rdna-gdn/worker$biased 0 rdna-gdn/worker$soft l-hv 1 l-hv 4 * 0 l-hv 4 * rdna-gdn/epsilon sf@ op-nn
    tensor-multiply rdna-gdn/worker$soft l-a rdna-gdn/worker$gates l-hv op-binary
    rdna-gdn/worker$qn rdna-gdn/worker$kn rdna-gdn/worker$v rdna-gdn/worker$gates rdna-gdn/worker$betas rdna-gdn/worker$raw l-recurrent recurrent-step
    nn-rms rdna-gdn/worker$raw l-gamma rdna-gdn/worker$normalized l-d l-hv l-d 4 * 0 l-d 4 * rdna-gdn/epsilon sf@ op-nn
    nn-sigmoid l-z 0 rdna-gdn/worker$zg l-d l-hv * 1 l-d l-hv * 4 * 0 l-d l-hv * 4 * rdna-gdn/epsilon sf@ op-nn
    tensor-multiply rdna-gdn/worker$normalized rdna-gdn/worker$zg l-result l-d l-hv * op-binary ;

\ rdna-gdn helper: queued worker.
: rdna-gdn/queued-worker
    ['] rdna-gdn/worker gpu-chain-run ;

\ Controls/weights must already be projected/converted FP32. ssm_a is the
\ negative converted -exp(A_log), not the original logarithmic training tensor.
\ Both states are serial-token owners with equal positions; reset/checkpoint
\ them together. All external spans/aliases are checked before either advances.
\ rdna-gdn helper: gdn step.
: gdn-step
    {: | l-qkv l-z l-alpha l-beta l-dt l-a l-weights l-gamma l-causal l-recurrent l-result l-d l-hk l-hv l-c l-work :}
    ( QKV Z alpha beta dt A conv-weights gamma causal recurrent result -- )
    to l-result to l-recurrent to l-causal to l-gamma to l-weights to l-a to l-dt to l-beta to l-alpha to l-z to l-qkv 0 to l-d 0 to l-hk 0 to l-hv 0 to l-c 0 to l-work
    l-recurrent recurrent-width to l-d l-recurrent recurrent-key-heads to l-hk l-recurrent recurrent-value-heads to l-hv
    l-hk 2* l-hv + l-d * to l-c
    l-causal causal-channels l-c <> l-causal causal-steps l-recurrent recurrent-steps <> or
    l-causal causal-taps 4 <> or l-causal causal-dilation 1 <> or l-causal causal-silu? 0= or s" GDN state geometry/position mismatch" ?err
    l-qkv l-c 4 * false tensor-buffer-check l-z l-d l-hv * 4 * false tensor-buffer-check
    l-alpha l-hv 4 * false tensor-buffer-check l-beta l-hv 4 * false tensor-buffer-check
    l-dt l-hv 4 * false tensor-buffer-check l-a l-hv 4 * false tensor-buffer-check
    l-weights l-c 16 * false tensor-buffer-check l-gamma l-d 4 * false tensor-buffer-check l-result l-d l-hv * 4 * true tensor-buffer-check
    l-qkv l-result tensor-disjoint l-z l-result tensor-disjoint l-alpha l-result tensor-disjoint l-beta l-result tensor-disjoint
    l-dt l-result tensor-disjoint l-a l-result tensor-disjoint l-weights l-result tensor-disjoint l-gamma l-result tensor-disjoint
    l-qkv l-causal l-recurrent rdna-gdn/disjoint-state l-z l-causal l-recurrent rdna-gdn/disjoint-state
    l-alpha l-causal l-recurrent rdna-gdn/disjoint-state l-beta l-causal l-recurrent rdna-gdn/disjoint-state l-dt l-causal l-recurrent rdna-gdn/disjoint-state l-a l-causal l-recurrent rdna-gdn/disjoint-state
    l-weights l-causal l-recurrent rdna-gdn/disjoint-state l-gamma l-causal l-recurrent rdna-gdn/disjoint-state l-result l-causal l-recurrent rdna-gdn/disjoint-state
    24 work-create to l-work l-qkv l-z l-alpha l-beta l-dt l-a l-weights l-gamma l-causal l-recurrent l-result l-work ['] rdna-gdn/queued-worker work-run ;

