\ On-disk tensor types and checked size arithmetic.
s" gguf/ggml-types.f" extend

\ Transactional mapped GGUF v3 reader and independent contexts.
s" gguf/gguf.f" extend

\ Owned single-file and split-shard manifests.
s" gguf/gguf-set.f" extend

\ Counted-path metadata and tensor printer.
s" gguf/dump.f" extend

\ Build the CPU reader without graphics or GPU dependencies.
s" firth-gguf" rebuild

