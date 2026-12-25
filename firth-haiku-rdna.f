\ Package the native RDNA 3.5 haiku compiler onto firth-raylib.
s" haiku-rdna/compat.f" extend

\ gfx1151 instruction emitter. kernel_prepare.f follows it.
s" haiku-rdna/rdna_asm.f" extend

\ Host cache of prepared kernel bytes.
s" haiku-rdna/kernel_prepare.f" extend

\ VGPR model stack and register allocator.
s" haiku-rdna/rdna_stack.f" extend

\ Optional output-buffer kernel prologue.
s" haiku-rdna/rdna_kernel.f" extend

\ Token scanner for the shader language.
s" haiku-rdna/shader_source.f" extend

\ Colon-definition language shared by native frontends.
s" haiku-rdna/shader_language.f" extend

\ AMDHSA v5 code-object writer.
s" haiku-rdna/elf.f" extend

\ ROCr queue, memory, and dispatch.
s" haiku-rdna/hsa.f" extend

\ Float32 math emitters.
s" haiku-rdna/rdna_math.f" extend

\ Complex float32 emitters.
s" haiku-rdna/rdna_complex.f" extend

\ Predicate-aware branch reconciliation.
s" haiku-rdna/rdna_control.f" extend

\ Salon-compatible random step.
s" haiku-rdna/rdna_random.f" extend

\ Per-pixel scratch ABI.
s" haiku-rdna/haiku_state.f" extend

\ Haiku words lowered to RDNA.
s" haiku-rdna/haiku-rdna.f" extend

\ Canvas, source, and frame helpers.
s" haiku-rdna/viewer.f" extend

\ Directory playlist.
s" haiku-rdna/haiku_slideshow.f" extend

\ haiku, salon, and export-haiku.
s" haiku-rdna/play.f" extend

\ Compile the package and write the native haiku image.
s" firth-haiku-rdna" rebuild
