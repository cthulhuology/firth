# GGUF for Firth

Run `make firth-gguf` from the repository root. This is the native Firth port of
the validated mmap reader, tensor-type traits, and multi-file manifests from
`~/forth/gguf`. Parsing needs neither a GPU nor graphics libraries.

```sh
./firth-gguf 's" /path/to/model.gguf" gguf-dump bye'
```

The existing `gguf-open`, metadata getters, tensor getters, independent reader
contexts, mapping borrows, and `gguf-set-*` APIs are preserved. The format is
GGUF v3, little endian. Scalar f32/f64 metadata getters return the raw bit
patterns; they do not push the float stack. `gguf-dump` prints metadata and tensor
geometry from a counted filename. The 43 original GGML type traits are retained;
unknown/removed types and incomplete quantization blocks are rejected.

Every cursor span, tensor span, alignment, and size calculation is checked.
Open is transactional: malformed files release their mapping, descriptor, and
metadata before throwing. `gguf-close` refuses a retained mapping. A manifest
owns each shard and rejects duplicate tensor names or inconsistent split
metadata. A set borrow must be released before `gguf-set-close`.

`gguf-context-new` allocates another reader. Use `gguf-with` to select it for one
existing accessor/open/close call; the previous reader is restored on exceptions.
`gguf-context-free` closes and frees an inactive context. The static default
reader and selection state are process-local in saved images. Applications
retaining heap contexts or manifests must also keep their own handles
process-local and close them explicitly.

The optional `make firth-gguf-rdna` image layers the same reader onto the shared
RDNA runtime. `gguf-gpu-stage` copies a validated tensor into an owned GPU buffer.
Alternatively, `gguf-gpu-open` registers and retains the mapping, and
`gguf-gpu-view` creates checked tensor views. Release views, then the registration,
then the GPU context, then the reader. Staged buffers remain valid after closing
the reader. This is a tensor handoff, not an inference engine.

The image oracle generates its own Forth fixtures. It checks 517 malformed files,
transactional recovery, contexts, split manifests, retained ownership, and row
slices without model downloads. `tests/gguf-gpu.f` is the optional gfx1151 test;
it checks staging, registered views, lifetime rejection, and native GPU results.
