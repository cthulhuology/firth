\ Exceptions, locals, deferred words, heap bindings, and C callbacks.
s" compat/host.f" extend

\ Package the RDNA 3.5 backend onto firth-raylib.
s" rdna/compat.f" extend

\ gfx1151 instruction emitter.
s" rdna/rdna_asm.f" extend

\ Scalar ALU and integer vector helpers.
s" rdna/rdna_scalar.f" extend

\ Direct branches and label fixups.
s" rdna/rdna_flow.f" extend

\ Host cache of prepared kernel bytes.
s" rdna/kernel_prepare.f" extend

\ VGPR model stack and register allocator.
s" rdna/rdna_stack.f" extend

\ Optional output-buffer kernel prologue.
s" rdna/rdna_kernel.f" extend

\ AMDHSA v5 code-object writer.
s" rdna/elf.f" extend

\ ROCr queue, memory, and dispatch.
s" rdna/hsa.f" extend

\ Float32 math emitters.
s" rdna/rdna_math.f" extend

\ Complex float32 emitters.
s" rdna/rdna_complex.f" extend

\ Predicate-aware branch reconciliation.
s" rdna/rdna_control.f" extend

\ Salon-compatible random step.
s" rdna/rdna_random.f" extend

\ Compile the package and write the RDNA backend image.
s" firth-rdna" rebuild

