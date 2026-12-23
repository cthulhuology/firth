Run these from the repository root with SwiftForth:

```
sf tests/image.f    # full oracle, including ELF and A -> B -> C
sf tests/elf.f      # static and dynamic ELF startup smokes
sf tests/abc.f      # self-compilation and byte-for-byte verification
```

The oracle writes all executables and fixtures in a private temporary directory.
It does not replace the repository's executables or shared library. The normal
build is `sf build.f`, which produces `./firth`; it shares `seed.f` with the
oracle. `bootstrap-output` in `ansi.f` selects the build destination and can be
overridden before loading `build.f`.

For the self-compilation check, SwiftForth assembles seed A and embeds the source
package: `const.f`, `core.f`, `asm.f`, `alu.f`, `syscall.f`, `image.f`, and `cli.f`. A compiles
that package and writes B. B compiles the same package and writes C. Both builds
run as native Firth processes; `image.f` writes their ELF headers, code,
dictionary, and source directly through Linux syscalls. SwiftForth validates all
three ELF layouts, compares the complete B and C files without normalization,
and executes B and C. Their runtime checks cover code origin, full-width
literals, strings, recursion, arithmetic, and counted loops (`selftest bye`
exits zero on success).

The oracle then moves B's ELF mappings by 256 MiB, updating only ELF metadata
and pointers in the saved data header. It executes that image and requires its
rebuilt output D to match C byte for byte. Instructions, dictionary entries,
and source remain untouched by this test.

The seed and self-built compiler use different initial layouts; the fixed point
being checked is B = C. Compilation order resolves code references without a
decoder or relocation pass. `org,` uses its position within the output image
to recover the code base from runtime RIP. String addresses are offsets from
that base. Only saved metadata specifies load addresses; dictionary offsets
are rebased and process state is excluded from the saved header. The saved
image contains the compiler's zero-initialized data; this is a compiler rebuild
path, not a general snapshot of arbitrary runtime data.

CLI checks run words directly as source arguments, then continue with stdin.
They verify the full data stack across lines, multi-line recursive definitions,
persistent string literals, signed 64-bit decimal output, file-to-stdin input,
dictionary listing, help, unknown words, unfinished definitions, and oversized
lines. Automated processes use `bye` or an EOF stream to terminate; terminals
receive a prompt. A file is selected with `s" example.f" run`, and a native
rebuild uses `s" firth.next" rebuild`.
