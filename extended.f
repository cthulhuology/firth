
\ Package floating-point support for compilation by the running Firth image.
s" fmath.f" extend

\ Package signature-driven C bindings after their floating-point dependencies.
s" ffi.f" extend

\ Package source inspection, disassembly, and the native trap debugger.
s" devel.f" extend

\ Compile the complete extended sources and write a reproducible executable.
s" firth" rebuild
