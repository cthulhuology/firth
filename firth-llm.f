\ Build the external LLM sources onto firth-rdna-compute, from the Firth root.
\ FIRTH_LLM_DIR defaults to $HOME/rdna/llm; FIRTH_LLM_IMAGE selects output.

\ Read build paths without embedding machine-specific source locations.
library llm-build-libc libc.dll libc.so.6

\ Obtain one optional environment variable.
function: getenv ( a -- a )

\ Keep the selected LLM source directory.
create llm-build-root 1024 allot

\ Assemble one absolute module filename.
create llm-build-path 2048 allot

\ Store a checked build path as a NUL-terminated string.
: llm-build-root! ( address bytes -- )
    dup 1000 > s" LLM source root exceeds 1000 bytes" ?err llm-build-root zplace ;

\ Stage one external module while keeping its retained source independent of filenames.
: llm-extend ( address bytes -- )
    {: a n | root bytes :} llm-build-root zcount to bytes to root
    bytes n + 2 + 2048 > s" LLM module path exceeds 2048 bytes" ?err
    root llm-build-path bytes move 47 llm-build-path bytes + c!
    a llm-build-path bytes 1+ + n move llm-build-path bytes n + 1+ extend ;

\ Select the configured checkout, or its documented location under HOME.
: llm-build-configure ( -- )
    z" FIRTH_LLM_DIR" getenv ?dup if zcount llm-build-root! exit then
    z" HOME" getenv dup 0= s" Set HOME or FIRTH_LLM_DIR" ?err
    zcount dup 980 > s" HOME path too long" ?err
    2dup llm-build-path swap move nip >r
    s" /rdna/llm" llm-build-path r@ + swap move
    llm-build-path r> 9 + llm-build-root! ;

llm-build-configure

\ compat.f
s" compat.f" llm-extend

\ Shared Firth transport binding.
s" fuse/fuse3.f" extend

\ Shared Firth transport binding.
s" fuse/fuse_callbacks.f" extend

\ qwen_ple.f
s" qwen_ple.f" llm-extend

\ gguf_quant.f
s" gguf_quant.f" llm-extend

\ qwen_profile.f
s" qwen_profile.f" llm-extend

\ token_unicode.f
s" token_unicode.f" llm-extend

\ tokenizer_core.f
s" tokenizer_core.f" llm-extend

\ token_spm.f
s" token_spm.f" llm-extend

\ llama_tokenizer.f
s" llama_tokenizer.f" llm-extend

\ qwen_limits.f
s" qwen_limits.f" llm-extend

\ qwen_prompt.f
s" qwen_prompt.f" llm-extend

\ qwen_indexer.f
s" qwen_indexer.f" llm-extend

\ qwen_storage.f
s" qwen_storage.f" llm-extend

\ qwen_prefill_storage.f
s" qwen_prefill_storage.f" llm-extend

\ qwen_decode.f
s" qwen_decode.f" llm-extend

\ qwen_prefill.f
s" qwen_prefill.f" llm-extend

\ qwen_model.f
s" qwen_model.f" llm-extend

\ llama_lora.f
s" llama_lora.f" llm-extend

\ mistral_profile.f
s" mistral_profile.f" llm-extend

\ llama_storage.f
s" llama_storage.f" llm-extend

\ llama_prefill_storage.f
s" llama_prefill_storage.f" llm-extend

\ llama_decode.f
s" llama_decode.f" llm-extend

\ llama_prefill.f
s" llama_prefill.f" llm-extend

\ llama_model.f
s" llama_model.f" llm-extend

\ llama_prompt_storage.f
s" llama_prompt_storage.f" llm-extend

\ mistral_prompt.f
s" mistral_prompt.f" llm-extend

\ llama_generate.f
s" llama_generate.f" llm-extend

\ session_engine.f
s" session_engine.f" llm-extend

\ session_native.f
s" session_native.f" llm-extend

\ qwen_session.f
s" qwen_session.f" llm-extend

\ fd_stream.f
s" fd_stream.f" llm-extend

\ backend.f
s" backend.f" llm-extend

\ Firth string-to-string conversation API.
s" chat.f" llm-extend

\ Lazy named model selection for interactive chat.
s" chat-models.f" llm-extend

\ serve_probe.f
s" serve_probe.f" llm-extend

\ control_registry.f
s" control_registry.f" llm-extend

\ control_tree.f
s" control_tree.f" llm-extend

\ control_namespace.f
s" control_namespace.f" llm-extend

\ fd_host.f
s" fd_host.f" llm-extend

\ session_sockets.f
s" session_sockets.f" llm-extend

\ session_notify.f
s" session_notify.f" llm-extend

\ session_reset.f
s" session_reset.f" llm-extend

\ session_select.f
s" session_select.f" llm-extend

\ runtime_profile.f
s" runtime_profile.f" llm-extend

\ serve_main.f
s" serve_main.f" llm-extend

\ Shared Firth transport binding.
s" fuse/epoll_example.f" extend

\ build-tokenize.f
s" build-tokenize.f" llm-extend

\ build-llama.f
s" build-llama.f" llm-extend

\ build-qwen.f
s" build-qwen.f" llm-extend

\ build-qwen-chat.f
s" build-qwen-chat.f" llm-extend

\ build-control.f
s" build-control.f" llm-extend

\ commands.f
s" commands.f" llm-extend

\ Write the requested image after compiling every source natively.
: llm-build-write ( -- )
    z" FIRTH_LLM_IMAGE" getenv ?dup if zcount else s" firth-llm" then rebuild ;

llm-build-write

