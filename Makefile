all: firth firth-raylib firth-haiku firth-rdna firth-haiku-rdna firth-shady


firth-kernel:
	sf build.f

firth: firth-kernel
	./firth-kernel 's" extended.f" run'

firth-raylib: firth firth-raylib.f raylib/compat.f raylib/cstruct.f \
		raylib/raylib_structs.f raylib/raylib.f raylib/bools.f \
		raylib/raylib_enums.f raylib/helpers.f raylib/raymath.f \
		raylib/common.f
	./firth 's" firth-raylib.f" run'

firth-haiku: firth-raylib firth-haiku.f haiku/glsl.f haiku/compile.f \
		haiku/run.f
	./firth-raylib 's" firth-haiku.f" run'

firth-rdna: firth-raylib firth-rdna.f rdna/compat.f rdna/rdna_asm.f \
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

.PHONY: all clean
clean:
	rm -f firth-kernel firth firth-raylib firth-haiku firth-rdna \
		firth-haiku-rdna firth-shady
