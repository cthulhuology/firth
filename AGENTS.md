# Working on Firth

Read `FIRTH.md` before changing the compiler. It describes the current build,
runtime, source order, ABI, and known limits. Keep it accurate when behavior
changes. The rules below capture deliberate design decisions; do not replace
them with conventional Forth behavior merely to simplify an implementation.

## Language semantics

- A definition becomes visible as soon as its dictionary entry is created,
  before its body exists. This enables recursion. Calling an unfinished body is
  the programmer's responsibility; do not hide definitions until completion.
- `:` creates a label at the permanent emission cursor. It emits no implicit
  return before the label. Consecutive definitions may share an address or fall
  through into each other.
- `;` emits only a native return. It does not close a definition or change the
  emission context. Multiple returns in one body, including `;` inside branches,
  must work. Do not introduce a colon-open flag or a single-return restriction.
- A blank or whitespace-only physical source line selects scratch, like `[`,
  without emitting permanent code or discarding the data stack. A comment-only
  line does not change context. Blank lines consumed inside strings or
  parenthesized comments remain string or comment content.
- `[` explicitly selects scratch. `]` finishes and executes scratch and restores
  permanent emission. Ordinary input refills preserve the selected context;
  permanent code can continue across lines after a return. EOF does not insert
  a return or infer that a definition has finished.
- Firth uses scratch compilation, not an ANSI interpretation/compilation state
  switch. Ordinary words compile calls; immediate words execute their compiling
  behavior. Preserve this model when implementing defining and control words.
- Keep control words consistent across the bootstrap and self-compiled compiler.
  Compilation references belong on the data stack; runtime loop state belongs
  on the return stack. Preserve nesting and the existing stack contracts.

## Source layout

Apply this layout throughout every `.f` file, including host code and tests:

```forth

\ Increment twice by falling through to add-one.
: add-two
    1+

\ Increment once and return.
: add-one
    1+ ;

```

- Put a blank line before the description comment and a blank line after each
  definition. Give each definition its own description and layout, including
  primitives, aliases, constants, values, and storage declarations.
- Keep the description comment directly above its declaration, with no blank
  lines between them, so source navigation and graph nodes can find the docs.
- Describe what the word does. Keep useful stack effects alongside the code.
- Do not put blank lines inside a colon body: they select scratch. Use
  backslash comment-only lines to divide a long body.
- Do not append `[` to ordinary definitions. Blank separators perform that
  selection. Explicit `[` remains useful in single-line source examples.
- Preserve terminating blank lines in source files. They can select scratch
  before subsequent input; they are not disposable trailing whitespace.
- Preserve literal string contents when reformatting. Source layout changes
  can change execution, so treat them as code changes.

## Bootstrap and image boundaries

- Keep the assembler unified in `asm.f` and host bootstrap machinery in
  `bootstrap.f`, with the merged bootstrap image and oracle library in `elf.f`.
  Do not resurrect separate host and target assemblers to work around ordering
  problems.
- Put ANSI Forth / SwiftForth compatibility workarounds in `ansi.f`. Preserve
  access to the host's ANSI control words rather than changing Firth's semantics
  to accommodate the host interpreter.
- The native compiler must compile the canonical sources and write its own ELF
  without a host interpreter, external assembler, or linker. Respect the source
  dependency order documented in `FIRTH.md` and packaged by `elf.f`.
- Source-rebuilt code and dictionary entries must refer to the new image, not code
  inside the running compiler. Fix missing dependencies and compilation order;
  do not mask them with an instruction decoder or post-build relocation repair.
- Calculate the runtime code origin from where the ELF actually loads. Keep
  fixed preferred mapping addresses in ELF/header layout metadata; do not embed
  those addresses as assumptions in executable code. Preserve the moved-image
  verification.
- A rebuild compiles embedded canonical source. Use `sf build.f` for edited base
  sources; use native `extend` and `rebuild` to incorporate extension files.
- `save` preserves live code, dictionary entries, retained source, and ordinary
  data without replaying input. Preserve the separate clean `rebuild` contract.
  Saved images restart the CLI with fresh stacks. Process-local data belongs in
  registered `volatile` ranges; sanitize output copies without changing the
  running process. Preserve the runtime mapping layout when saving live pointers.
- Keep `fmath.f`, `ffi.f`, and `devel.f` out of the SwiftForth bootstrap and cross-compile
  stage. The native `firth-kernel` builds them from source via `extended.f`,
  producing the official `firth`. `extend` stages module text; `rebuild` compiles the
  complete package, embeds it, and writes the new executable. Do not substitute
  host-compiled extension bodies. `libdl.f` supplies the base call primitives;
  `elf-layout.f` shares host/native ELF metadata construction.
- Preserve libc initialization before entering the normal Firth runtime. Loader
  imports must be resolved anew in each process; never serialize resolved C
  addresses or library handles into compiler images. Keep the shared metadata
  writer common to host and native builds, and exercise library calls before
  rebuilding in A -> B -> C and moved-image tests. FFI wrappers must store source
  and data offsets in generated code, resolve symbols lazily in each process,
  preserve x87 values across C calls, and keep the native stack aligned.

## Tools, tests, and CLI

- No Python: do not add Python source, scripts, dependencies, build steps, or
  tests. Write maintained build and image-test logic in Forth. SwiftForth is the
  oracle, and image behavior must be testable from `.f` code.
- Run commands from the repository root. Build `firth-kernel` with `sf build.f`,
  then build the official `firth` with `./firth-kernel 's" extended.f" run'`.
  Running `bootstrap.f` directly produces a smoke image, not the full compiler,
  and can overwrite `firth-kernel`; use the normal build for the working executable.
- For compiler, runtime, or `.f` layout changes, run `sf tests/image.f` before
  handing back the work. Add relevant regression cases to this oracle. Focused
  entry points are `sf tests/elf.f`, `sf tests/abc.f`, and
  `sf tests/extended.f` and `sf tests/devel.f`; all are included in the full suite. Documentation-only
  changes do not require rebuilding.
- Preserve A -> B -> C verification: SwiftForth creates A, A compiles B, and B
  compiles C. B and C must be byte-identical as complete files. Do not normalize
  away differences. The image with shifted ELF load addresses must also execute
  and rebuild to the same compiler image.
- Keep generated test executables, libraries, inputs, and logs in private
  temporary directories. Tests must not overwrite repository artifacts. The
  library integration test may use `cc` to build its shared-library fixture.
- The CLI runs words directly from arguments, then accepts stdin. Keep commands
  such as `words`, `selftest`, `run`, `rebuild`, and `bye` ordinary Firth words.
  Do not add dash flags or a separate command parser.
- Unknown CLI words report a diagnostic, discard pending scratch code on that
  line, reset data/return/float stacks, and resume input. Do not exit the process
  for an unknown token or hide unfinished definitions during recovery.
- Disassembly must read actual bytes and track `asm.f`'s encodings in Forth;
  do not add LLVM or an external disassembler dependency. Keep range checks,
  explicit `db` fallback, early returns, and shared-label display behavior.
  Developer locations use one-based lines within the complete internal source
  segment, independent of filenames and current `'TIB`. `locate` includes the
  contiguous preceding comment block. SIGTRAP debugging must
  preserve the interrupted stacks, scratch, parser, hooks, and floating state;
  never serialize breakpoint patches or process-local signal contexts.
- Preserve unrelated working-tree changes. Keep implementation documentation in
  `FIRTH.md` and agent rules here rather than adding stale handoff or plan files.
