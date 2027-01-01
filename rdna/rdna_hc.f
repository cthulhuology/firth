\ Firth port of rdna35/rdna_hc.f.
\ Hyper-connection read/scatter composition. Matrices/norm IDs are supplied
\ by a model adapter; shared GGUF products handle all supported storage types.
\ Temporary gates used by rdna-hc/worker.
0 value rdna-hc/worker$gates

\ Temporary mixed used by rdna-hc/worker.
0 value rdna-hc/worker$mixed

\ Temporary scatter used by rdna-hc/worker.
0 value rdna-hc/worker$scatter

\ rdna-hc helper: worker.
: rdna-hc/worker
    {: | l-residual l-set l-norm l-down l-up l-inject l-streams l-work l-width l-flat l-rank l-gamma l-normalized l-low l-scaling l-activated :}
    ( residual set norm down up inject streams work -- mixed scatter )
    to l-work to l-streams to l-inject to l-up to l-down to l-norm to l-set to l-residual 0 to l-width 0 to l-flat 0 to l-rank 0 to l-gamma 0 to l-normalized 0 to l-low 0 to l-scaling 0 to l-activated 0 to rdna-hc/worker$gates 0
    to rdna-hc/worker$mixed 0 to rdna-hc/worker$scatter
    l-down 0 l-set gguf-set-ne to l-flat l-down 1 l-set gguf-set-ne to l-rank l-flat l-streams / to l-width
    l-norm l-flat l-set gguf-f32-copy l-work remember-work to l-gamma
    l-flat 4 * l-work work-buffer to l-normalized l-rank 4 * l-work work-buffer to l-low
    l-rank 4 * l-work work-buffer to l-scaling l-rank 4 * l-work work-buffer to l-activated
    l-flat 4 * l-work work-buffer to rdna-hc/worker$gates l-width 4 * l-work work-buffer to rdna-hc/worker$mixed
    l-scaling gpu-host drop l-rank 0 do 1e0 l-streams s>f f/ dup i 4 * + sf! loop drop
    nn-rms l-residual l-gamma l-normalized l-width l-streams l-width 4 * dup dup 1e-6 op-nn
    l-down 0 l-set l-normalized l-low gguf-product tensor-multiply l-low l-scaling l-activated l-rank op-binary
    tensor-silu l-activated 0 l-low l-rank op-binary l-up 0 l-set l-low rdna-hc/worker$gates gguf-product
    mix-gated-mean l-streams l-width l-normalized rdna-hc/worker$gates 0 rdna-hc/worker$mixed op-mix
    0 to rdna-hc/worker$scatter l-inject -1 <> if
    l-streams 4 * l-work work-buffer to rdna-hc/worker$scatter l-inject 0 l-set l-normalized rdna-hc/worker$scatter gguf-product
    l-streams 4 * l-work work-buffer to l-scaling l-scaling gpu-host drop l-streams 0 do 1e0 l-streams s>f f/ dup i 4 * + sf! loop drop
    tensor-multiply rdna-hc/worker$scatter l-scaling rdna-hc/worker$scatter l-streams op-binary then
    rdna-hc/worker$mixed l-work work-keep rdna-hc/worker$scatter if rdna-hc/worker$scatter l-work work-keep else 0 then ;

\ rdna-hc helper: queued worker.
: rdna-hc/queued-worker
    ['] rdna-hc/worker gpu-chain-run ;

\ Return owned mixed and injection outputs. inject=-1 implements the final
\ output-head mixer. Gammas already include the converter's (1+w) folding.
\ rdna-hc helper: hc read.
: hc-read
    {: | l-residual l-set l-norm l-down l-up l-inject l-streams l-flat l-rank l-width :}
    ( residual set norm down up inject streams -- mixed scatter )
    to l-streams to l-inject to l-up to l-down to l-norm to l-set to l-residual 0 to l-flat 0 to l-rank 0 to l-width
    l-streams 2 9 within 0= s" HC stream count must be 2..8" ?err
    l-down 2 l-set gguf-rank? l-up 2 l-set gguf-rank? l-inject -1 <> if l-inject 2 l-set gguf-rank? then
    l-down 0 l-set gguf-set-ne to l-flat l-down 1 l-set gguf-set-ne to l-rank
    l-flat l-streams mod s" HC projection is not stream divisible" ?err l-flat l-streams / to l-width
    l-up 0 l-set gguf-set-ne l-rank <> l-up 1 l-set gguf-set-ne l-flat <> or s" HC up projection shape" ?err
    l-inject -1 <> if l-inject 0 l-set gguf-set-ne l-flat <> l-inject 1 l-set gguf-set-ne l-streams <> or s" HC inject projection shape" ?err then
    l-residual l-flat 4 * false tensor-buffer-check
    l-residual l-set l-norm l-down l-up l-inject l-streams 20 work-create ['] rdna-hc/queued-worker work-run ;

\ rdna-hc helper: hc scatter.
: hc-scatter
    {: | l-residual l-block l-injection l-result l-hidden l-streams :}
    ( residual block injection result hidden streams -- )
    to l-streams to l-hidden to l-result to l-injection to l-block to l-residual
    mix-residual l-streams l-hidden l-residual l-block l-injection l-result op-mix ;

