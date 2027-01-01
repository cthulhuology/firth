\ Reusable tensor, quantization, attention, recurrent, routing and adapter kernels.

\ tensor-compat.f
s" rdna/tensor-compat.f" extend

\ rdna_memory.f
s" rdna/rdna_memory.f" extend

\ rdna_reduce.f
s" rdna/rdna_reduce.f" extend

\ gpu_static.f
s" rdna/gpu_static.f" extend

\ gemv_policy.f
s" rdna/gemv_policy.f" extend

\ rdna_lds.f
s" rdna/rdna_lds.f" extend

\ rdna_tensor.f
s" rdna/rdna_tensor.f" extend

\ rdna_tensor_host.f
s" rdna/rdna_tensor_host.f" extend

\ rdna_argmax.f
s" rdna/rdna_argmax.f" extend

\ rdna_nn.f
s" rdna/rdna_nn.f" extend

\ rdna_quant_host.f
s" rdna/rdna_quant_host.f" extend

\ rdna_quant.f
s" rdna/rdna_quant.f" extend

\ rdna_attention.f
s" rdna/rdna_attention.f" extend

\ rdna_kv.f
s" rdna/rdna_kv.f" extend

\ gguf_set_gpu.f
s" rdna/gguf_set_gpu.f" extend

\ gguf_products.f
s" rdna/gguf_products.f" extend

\ gguf_grouped.f
s" rdna/gguf_grouped.f" extend

\ rdna_gates.f
s" rdna/rdna_gates.f" extend

\ rdna_conv.f
s" rdna/rdna_conv.f" extend

\ rdna_delta.f
s" rdna/rdna_delta.f" extend

\ rdna_state.f
s" rdna/rdna_state.f" extend

\ rdna_mix.f
s" rdna/rdna_mix.f" extend

\ rdna_ple_gate.f
s" rdna/rdna_ple_gate.f" extend

\ rdna_work.f
s" rdna/rdna_work.f" extend

\ rdna_ops.f
s" rdna/rdna_ops.f" extend

\ rdna_kpool.f
s" rdna/rdna_kpool.f" extend

\ rdna_block_score.f
s" rdna/rdna_block_score.f" extend

\ rdna_block_select.f
s" rdna/rdna_block_select.f" extend

\ rdna_gdn.f
s" rdna/rdna_gdn.f" extend

\ rdna_hc.f
s" rdna/rdna_hc.f" extend

\ rdna_moe.f
s" rdna/rdna_moe.f" extend

\ rdna_moe_batch.f
s" rdna/rdna_moe_batch.f" extend

\ rdna_ple.f
s" rdna/rdna_ple.f" extend

\ rdna_qsa.f
s" rdna/rdna_qsa.f" extend

\ rdna_ngram.f
s" rdna/rdna_ngram.f" extend

\ route_sort.f
s" rdna/route_sort.f" extend

\ rdna_route.f
s" rdna/rdna_route.f" extend

\ rdna_imrope.f
s" rdna/rdna_imrope.f" extend

\ rdna_rope.f
s" rdna/rdna_rope.f" extend

\ rdna_lora.f
s" rdna/rdna_lora.f" extend

\ rdna_compute.f
s" rdna/rdna_compute.f" extend

\ Build the compute library without loading any LLM policy or model.
s" firth-rdna-compute" rebuild

