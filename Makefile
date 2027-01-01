all: firth firth-raylib firth-haiku firth-rdna firth-haiku-rdna firth-shady \
	firth-host firth-curl firth-gguf firth-sqlite firth-fuse firth-editor


firth-kernel:
	sf build.f

firth: firth-kernel
	./firth-kernel 's" extended.f" run'

firth-raylib: firth firth-raylib.f compat/core.f raylib/compat.f raylib/cstruct.f \
		raylib/raylib_structs.f raylib/raylib.f raylib/bools.f \
		raylib/raylib_enums.f raylib/helpers.f raylib/raymath.f \
		raylib/common.f
	./firth 's" firth-raylib.f" run'

firth-haiku: firth-raylib firth-haiku.f haiku/glsl.f haiku/compile.f \
		haiku/run.f
	./firth-raylib 's" firth-haiku.f" run'

firth-rdna: firth-raylib firth-rdna.f compat/host.f rdna/compat.f rdna/rdna_asm.f \
		rdna/rdna_scalar.f rdna/rdna_flow.f rdna/kernel_prepare.f \
		rdna/rdna_stack.f rdna/rdna_kernel.f rdna/elf.f rdna/hsa.f \
		rdna/rdna_math.f rdna/rdna_complex.f rdna/rdna_control.f \
		rdna/rdna_random.f
	./firth-raylib 's" firth-rdna.f" run'

firth-haiku-rdna: firth-rdna firth-haiku-rdna.f \
		haiku-rdna/shader_source.f haiku-rdna/shader_language.f \
		haiku-rdna/haiku_state.f haiku-rdna/haiku-rdna.f \
		haiku-rdna/viewer.f haiku-rdna/haiku_slideshow.f \
		haiku-rdna/play.f
	./firth-rdna 's" firth-haiku-rdna.f" run'

firth-shady: firth-haiku-rdna firth-shady.f shady/ttf.f shady/slug.f \
		shady/slug-kernel.f shady/host.f shady/check.f shady/gpu.f \
		shady/view.f shady/grid.f shady/crawl.f shady/show.f
	./firth-haiku-rdna 's" firth-shady.f" run'

firth-editor: firth-shady firth-editor.f compat/io.f editor/shell-bindings.f editor/fork-bindings.f editor/model.f \
		editor/inspect.f editor/navigate.f editor/data.f editor/debugger.f editor/schedule.f editor/layout.f editor/execution.f editor/graph.f editor/compile.f editor/fork.f editor/window.f editor/shell.f editor/main.f
	./firth-shady 's" firth-editor.f" run'
	mv -f firth-editor.next firth-editor

firth-host: firth firth-host.f compat/core.f compat/host.f compat/io.f
	./firth 's" firth-host.f" run'

firth-curl: firth-host firth-curl.f curl/curl.f curl/download.f curl/pkg.f
	./firth-host 's" firth-curl.f" run'

firth-gguf: firth-host firth-gguf.f gguf/ggml-types.f gguf/gguf.f \
		gguf/gguf-set.f gguf/dump.f
	./firth-host 's" firth-gguf.f" run'

firth-sqlite: firth-host firth-sqlite.f sqlite/sqlite.f
	./firth-host 's" firth-sqlite.f" run'

firth-fuse: firth-host firth-fuse.f fuse/fuse3.f fuse/fuse_callbacks.f \
		fuse/example.f fuse/epoll_example.f fuse/serve.f
	./firth-host 's" firth-fuse.f" run'

firth-gguf-rdna: firth-rdna firth-gguf-rdna.f compat/io.f gguf/ggml-types.f \
		gguf/gguf.f gguf/gguf-set.f gguf/gguf-gpu.f
	./firth-rdna 's" firth-gguf-rdna.f" run'

# Optional external serving checkout; no model weights are needed to build.
FIRTH_LLM_DIR ?= $(HOME)/rdna/llm
FIRTH_LLM_IMAGE ?= firth-llm

firth-rdna-compute: firth-gguf-rdna firth-rdna-compute.f $(wildcard rdna/*.f)
	./firth-gguf-rdna 's" firth-rdna-compute.f" run'

firth-llm: firth-rdna-compute firth-llm.f $(wildcard $(FIRTH_LLM_DIR)/*.f) fuse/fuse3.f fuse/fuse_callbacks.f fuse/epoll_example.f
	FIRTH_LLM_DIR="$(FIRTH_LLM_DIR)" FIRTH_LLM_IMAGE="$(FIRTH_LLM_IMAGE).next" ./firth-rdna-compute 's" firth-llm.f" run'
	mv -f "$(FIRTH_LLM_IMAGE).next" "$(FIRTH_LLM_IMAGE)"

firth-editor-llm: firth-llm firth-editor-llm.f firth-haiku-rdna.f firth-shady.f firth-editor.f \
		$(wildcard haiku-rdna/*.f shady/*.f editor/*.f)
	"$(abspath $(FIRTH_LLM_IMAGE))" 's" firth-editor-llm.f" run'
	mv -f firth-editor-llm.next firth-editor-llm

editor-llm-test: firth-editor-llm
	./firth-editor-llm 's" tests/editor-llm.f" run'

llm-test: firth-llm
	$(MAKE) -C "$(FIRTH_LLM_DIR)" FIRTH_DIR="$(CURDIR)" test

.PHONY: all clean llm-test firth-llm editor-llm-test
clean:
	rm -f firth-kernel firth firth-raylib firth-haiku firth-rdna \
		firth-haiku-rdna firth-shady firth-host firth-curl firth-gguf \
		firth-sqlite firth-fuse firth-gguf-rdna firth-rdna-compute firth-llm firth-llm.next firth-editor firth-editor.next \
		firth-editor-llm firth-editor-llm.next
