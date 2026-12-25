all: firth firth-raylib firth-haiku firth-haiku-rdna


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

firth-haiku-rdna: firth-raylib firth-haiku-rdna.f haiku-rdna/compat.f \
		haiku-rdna/rdna_asm.f haiku-rdna/kernel_prepare.f \
		haiku-rdna/rdna_stack.f haiku-rdna/rdna_kernel.f \
		haiku-rdna/shader_source.f haiku-rdna/shader_language.f \
		haiku-rdna/elf.f haiku-rdna/hsa.f haiku-rdna/rdna_math.f \
		haiku-rdna/rdna_complex.f haiku-rdna/rdna_control.f \
		haiku-rdna/rdna_random.f haiku-rdna/haiku_state.f \
		haiku-rdna/haiku-rdna.f haiku-rdna/viewer.f \
		haiku-rdna/haiku_slideshow.f haiku-rdna/play.f
	./firth-raylib 's" firth-haiku-rdna.f" run'

.PHONY: all clean
clean:
	rm -f firth-kernel firth firth-raylib firth-haiku firth-haiku-rdna
