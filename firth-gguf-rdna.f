\ Shared file/mapping support layered onto the existing RDNA image.
s" compat/io.f" extend

\ Reuse the CPU reader and manifest implementation.
s" gguf/ggml-types.f" extend

\ Transactional mapped GGUF v3 reader and independent contexts.
s" gguf/gguf.f" extend

\ Owned single-file and split-shard manifests.
s" gguf/gguf-set.f" extend

\ Optional owned staging or retained zero-copy GPU views.
s" gguf/gguf-gpu.f" extend

\ Build the optional GGUF-to-RDNA handoff image.
s" firth-gguf-rdna" rebuild

