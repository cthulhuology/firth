# Firth

Firth is a self-compiling Forth implementation for Linux x86-64. It emits
native machine code with its own assembler and saves a standalone ELF64
executable containing the compiler, dictionary, and compiler sources.
SwiftForth64 provides the initial bootstrap and the test oracle. The running
`firth` executable evaluates source and rebuilds itself using Linux syscalls.
Its ELF loader initializes libc before entering Firth, enabling calls into
shared system libraries.

This document describes the current implementation. The `.f` sources define
its behavior; unfinished extensions are identified separately below.

## Build and run

Run commands from the repository root with SwiftForth's `sf` on the path:

```sh
sf build.f
./firth-kernel 's" extended.f" run'
./firth
```

`sf build.f` writes and checks `./firth-kernel`, the base compiler and CLI.
The kernel compiles `fmath.f`, `ffi.f`, and `devel.f` through `extended.f` to produce
`./firth`, the official executable with floating-point, C bindings, and developer tools. Both
executables use mode `0700`. The bootstrap uses a private temporary directory
for the seed. Linux's `timeout` command is required by the build. The host uses
SwiftForth's libc bindings for temporary directories and file permissions.

Arguments are Firth source, separated by spaces. There are no option flags
or separate command parser. After evaluating the arguments, Firth continues
reading stdin. A terminal receives the `firth> ` prompt; redirected input
receives no prompt. `bye` exits immediately with status zero.

```sh
./firth 20 22 + . cr bye
./firth ': answer 20 22 + ; [ answer . cr bye'
./firth words bye
./firth help bye
./firth selftest bye
printf '20\n22 + . cr\n' | ./firth
```

Quote source to prevent shell expansion, especially for `*`, parentheses,
string literals, and names containing shell metacharacters. Word lookup is
case-sensitive. Cells are 64 bits. Numeric input accepts decimal numbers,
leading `-`, and `$`-prefixed hexadecimal digits; `.` prints signed decimal
and a trailing space. `firth-kernel` supplies integer arithmetic; `firth` also
supplies a separate floating stack and signature-driven C bindings.

### Input and utility words

| Word | Stack effect | Behavior |
| --- | --- | --- |
| `help` | `--` | Print usage and examples. |
| `words` | `--` | Print dictionary names, newest first, including shadowed entries. |
| `.` | `n --` | Print a signed cell and a space, including the full signed 64-bit range. |
| `type` | `a n --` | Write bytes to stdout. |
| `emit` | `c --` | Write one byte to stdout. |
| `cr`, `space` | `--` | Write newline or space. |
| `key` | `-- c` | Read the next input byte; return `-1` at EOF. |
| `run` | `a n --` | Select a file as the next input stream, then resume stdin at file EOF. |
| `extend` | `a n --` | Append a file to staged canonical source for the next native rebuild. |
| `rebuild` | `a n --` | Compile the embedded compiler sources to the named executable and exit. |
| `save` | `a n --` | Save the live dictionary, code, retained source, and ordinary data; continue the session. |
| `volatile` | `a n --` | Mark allocated data that must be zero in saved executables. |
| `selftest` | `--` | Check runtime origin, literals, strings, recursion, arithmetic, and loops. |
| `bye` | `--` | Exit zero. |

For file input and a native rebuild:

```sh
./firth 's" example.f" run'
./firth 's" firth.next" rebuild'
cmp firth firth.next
```

`run` is an ordinary word. The rest of its current fragment executes before
Firth reads the selected file. Put code that depends on that file's definitions
inside the file or in later stdin input. File selection uses one input stream;
there is no nested include stack.

The CLI accepts up to 256 bytes per input line and 256 bytes per file path.
Definitions can span lines. A blank or whitespace-only line selects scratch,
just like `[`, while preserving the data stack. Input is
appended to the persistent source segment so dictionary names and string
literals remain valid when later lines arrive. Stdin EOF exits zero; it neither
inserts a return nor infers that a definition has finished. Unknown words report
the token on stderr, discard the failing line's pending scratch fragment, clear
the data, return, and floating stacks, and resume on the next input line. Existing
definitions remain visible, including any unfinished definition; calling an
unfinished body remains the programmer's responsibility. Oversized input and
failed I/O exit `1`; compiler-build failures use separate nonzero statuses.

### Calling system libraries

The normal executable initializes libc and supplies these ordinary words:

| Word | Stack effect | Behavior |
| --- | --- | --- |
| `open-library` | `a n -- handle` | Open a counted path with `RTLD_NOW`; zero indicates failure. |
| `find-symbol` | `handle a n -- address` | Resolve a counted name; handle zero selects `RTLD_DEFAULT`. |
| `dlopen` | `path-z flags -- handle` | Raw loader call with a NUL-terminated path and caller-selected flags. |
| `dlsym` | `handle name-z -- address` | Raw lookup with a NUL-terminated name. |
| `dlclose` | `handle -- status` | Release a library reference; zero indicates success. |
| `dlerror` | `-- message-z` | Return and clear the loader error; zero means no pending error. |
| `c6` | `a1 a2 a3 a4 a5 a6 address -- result` | Call a System V function with six integer/pointer argument cells. |

For example, call libc's `getpid` directly from the CLI:

```sh
./firth '0 0 0 0 0 0 s" libc.so.6" open-library s" getpid" find-symbol c6 . cr bye'
```

Push arguments in C order and pad unused argument positions with zeros. `c6`
uses `rdi`, `rsi`, `rdx`, `rcx`, `r8`, and `r9`, aligns the native stack to 16
bytes before calling C, restores it afterward, and leaves the result in `rax`.
An external function address is a process address, not a Firth execution token;
call it with `c6`, not `execute`. Handles and resolved addresses are process-local.

On failure, `dlerror dup if zcount type cr else drop then` prints the loader's
diagnostic. Clear any previous error before a lookup when using `dlerror` to
distinguish a missing symbol from a symbol whose address is zero. Counted-name
helpers use the bounded, reusable `>path` buffer; raw calls allow separately
managed NUL-terminated strings. Keep a library open while using its symbols.

Use the signature-driven bindings below for floating-point arguments/results,
aggregates, and arguments beyond the six register slots. Callbacks remain
unimplemented. `c6` itself supplies only integer/pointer arguments.

## Sources and build stages

| File | Role |
| --- | --- |
| `build.f` | SwiftForth build entry point; produce the self-built `firth-kernel`. |
| `elf.f` | Merged host library for seed generation, source packaging, dynamically linked ELF serialization, and oracle fixtures. |
| `bootstrap.f` | Host dictionary, cursor adapters, and initial kernel/ALU assembly. Standalone execution builds an arithmetic startup smoke. |
| `ansi.f` | SwiftForth compatibility shim and saved ANSI control words. |
| `const.f` | System-field offsets and segment capacities, shared by host and target. |
| `core.f` | Native evaluator, parsing, dictionary, defining words, scratch management, and bootstrap control words. |
| `asm.f` | Unified x86-64 assembler and control-flow compilation words. |
| `alu.f` | Immediate words that inline stack, arithmetic, comparison, and memory operations. |
| `syscall.f` | Native `sys6` and Linux syscall wrappers. |
| `image.f` | Firth-native compiler rebuild and ELF writer. |
| `cli.f` | Argument/stdin/file input, output words, diagnostics, and the normal `main`. |
| `elf-layout.f` | Shared host/native ELF interpreter, imports, relocations, and dynamic-table writer. |
| `libdl.f` | Native System V integer/pointer C calls and dlopen/dlsym/dlclose/dlerror primitives. |
| `fmath.f` | Native floating-point extension, compiled by the base image. |
| `ffi.f` | Native signature-driven C FFI extension, compiled after fmath.f. |
| `devel.f` | Native source inspection, byte disassembler, stack inspection, and SIGTRAP debugger. |
| `extended.f` | Native build recipe producing the official `firth`; never loaded by SwiftForth. |
| `tests/image.f` | Full SwiftForth oracle. |
| `tests/elf.f` | ELF-only oracle entry point. |
| `tests/abc.f` | Self-compilation and CLI oracle entry point. |
| `tests/extended.f` | Native extension, floating-point, and FFI oracle entry point. |
| `tests/extensions.f` | Shared SwiftForth extension oracle and generated C fixtures. |
| `tests/devel.f` | Developer and extension oracle entry point. |
| `tests/developer.f` | Shared assembler/decoder and breakpoint/trap integration checks. |
| `tests/snapshot.f` | Live image, source-location, data persistence, and snapshot/rebuild checks. |
The normal build has two stages:

1. SwiftForth loads `elf.f` and `bootstrap.f`. The host uses `asm.f` to assemble
   the kernel and ALU emitters, supplies callable target constants, and writes
   temporary seed A. A contains the compiler source package and warmup input
   that supplies the assembler, syscalls, image writer, and CLI.
2. A evaluates source that invokes `rebuild`. Firth compiles the canonical
   package, writes the new executable through its own ELF writer, and exits.
   The host runs `selftest bye` in that executable and saves it as `./firth-kernel`.
   Run `./firth-kernel 's" extended.f" run'` to compile the extensions into
   the official `./firth` executable using the native compiler.

The canonical source order is:

```text
const.f -> core.f -> asm.f -> alu.f -> syscall.f -> libdl.f
        -> elf-layout.f -> image.f -> cli.f
```

A trailing `build-finish` completes the image. The same packaging and seed
writer serve the production build and the oracle. No external assembler or
linker participates in the normal image build. No Python is used in the
project's build or tests.

`bootstrap-library` in `ansi.f` suppresses the standalone bootstrap smoke when
loading it as a library. `bootstrap-output` selects the normal build or
standalone bootstrap output path; its default is `firth-kernel`. To change it, define
it after loading `ansi.f` and before including `build.f`. `elf.f` is a library
used by the build and oracle; the old standalone dynamic proof has been replaced.
Running `bootstrap.f` directly writes the smoke image to its configured path,
so use `build.f` to produce the complete compiler.

## Compilation and evaluation

Firth uses scratch compilation rather than the conventional ANSI Forth
interpretation/compilation state model.

An input buffer normally starts with the emission cursor redirected to an
executable scratch page. Ordinary words compile calls. Immediate words execute
their compilation behavior, often emitting inline instructions. Numeric tokens
emit code to push their values. At the input boundary, Firth appends a return,
restores the permanent emission cursor, and executes the scratch fragment.
Assembler calls in that fragment then emit permanent code.

`def name` flushes pending scratch, creates an entry at the permanent cursor,
and gathers assembler calls in scratch. A following definition boundary,
`immediate`, or input boundary executes the fragment. A native primitive must
emit its own return or tail branch. For example:

```forth

\ Return the answer.
def answer
    rax 42 #mov,
    ret,
```

`: name` records a label at the permanent cursor and selects permanent code
emission. It does not insert an instruction before the label. `;` emits only
`RET`; it does not close a definition or switch the cursor. A body may contain
several returns, including returns inside branches:

```forth

\ Return early on a true flag.
: choose
    if 42 ; then
    7 ;

1 choose . 0 choose . cr
```

Adjacent colon labels can share an address or fall through into one another:

```forth

\ Increment twice by falling through to add-one.
: add-two 1+

\ Increment once and return.
: add-one 1+ ;

40 add-two . 41 add-one . cr
```

An empty or whitespace-only source line selects scratch for subsequent input,
just like `[`. It emits no permanent instructions, so definitions separated by
blank lines can still fall through. Comment-only lines keep the current context;
blank lines consumed inside strings or parenthesized comments are literal or
comment content. Explicit `[` remains useful for single-line CLI source.
`]` finishes and executes scratch, restoring permanent emission.

Input boundaries preserve the selected context: scratch fragments execute and
start fresh scratch, while permanent emission continues at the same cursor
across refills, even after a return. There is no colon-open flag or inferred
definition boundary.

### Source layout

All `.f` files use a blank line, a backslash comment describing the definition,
and then the definition. Definitions end with a blank line; trailing `[` markers
are unnecessary. Keep blank lines out of colon bodies because they select
scratch. Use comment-only lines to divide a long body. SwiftForth host files
follow the same layout for consistency.

```forth

\ Add two numbers.
: add-two-numbers
    + ;

```

Constants, values, and data-defining words finish their operand fragments before
emitting their bodies. Their operands must be evaluated in scratch; `immediate`
also resumes scratch after marking the latest dictionary entry.

**Definitions become visible when their dictionary entries are created, before
their bodies exist.** This enables recursion. Calling an unfinished body is the
programmer's responsibility. Compiler words that redefine themselves use stable
implementation names while installing their public names.

### Token dispatch

For each token, `eval` invokes these hooks in order:

| Hook | Operation |
| --- | --- |
| `>LOOKUP` | Parse the next token and return its signed execution token, or zero. |
| `>EXECUTE` | If the xt is negative, execute the immediate word and return the handled marker `-1`. |
| `>COMPILE,` | If the xt is positive, emit a relative call and return `-1`. |
| `>NUMBER,` | For unresolved tokens, parse and emit a literal; return `1` for an invalid token. |
| `>ERROR` | Handle invalid tokens, otherwise remove dispatch bookkeeping. |

`execute,` implements the immediate dispatch step; `execute` is the ordinary
word that consumes an xt and runs the referenced code. `parse` updates `>IN`,
`IN>`, and `#IN`; `token`/`parse-name` expose token bytes. Comments `\` and `(`
consume input during compilation. `number?` is a separate decimal conversion
word; the evaluator's `number,` also accepts hexadecimal literals.

`:HEADER` stages replacement hooks in six cells at offsets 320 through 360.
They become active after the input fragment finishes, keeping evaluator
replacement out of unfinished bodies.

### Dictionary and data definitions

Dictionary entries occupy three 64-bit cells, or 24 bytes:

| Entry offset | Contents |
| --- | --- |
| `0` | Signed execution token: byte offset from the code base; negative means immediate. |
| `8` | Name length in bytes. |
| `16` | Name's byte offset from the persistent source base. |

The first entry is a zeroed sentinel. Lookup walks backward from `>LAST` in
24-byte steps; the newest matching name wins. Zero is reserved for failed
lookup. Names remain in source storage. `entry,` stores the source-relative
offset `('TIB + IN>) - 'SOURCE`, where `IN>` is the token's offset within the
current input buffer. Lookup compares the current token at `'TIB + IN>` with
the stored name at `'SOURCE + entry[16]`, using the recorded length.
`'TIB` may point anywhere within retained source; it need not equal `'SOURCE`.
The stored name offset is relative to the source segment, not the code base or
the ELF file. The CLI appends each input line to retained source and sets
`'TIB` to that line's start.

`constant`/`const` emit code that pushes a value. `value` emits a shadow data
offset, getter, and setter; `to` emits a call to the setter. `create` emits code
that turns its saved data offset into an address through `>dfa`; `variable`
adds a cell of storage. `here`, `allot`, and `,` use `'DATA + >DATA`. `@d` and
`!d` access cells relative to the header base.

The normal image provides these word families in addition to the CLI utilities
and assembler. Use `words` to inspect the actual dictionary, including its
implementation helpers.

| Family | Words |
| --- | --- |
| Labels, returns, defining | `: ; def constant const value to create variable immediate` |
| Stack | `dup drop swap over nip tuck rot -rot 2dup 2drop ?dup` |
| Return stack | `>r r> r@ @r` |
| Integer arithmetic | `+ - * / negate neg 1+ 1- min max` |
| Bits | `and or xor not invert lshift rshift << >>` |
| Comparison | `= <> < <= > >= 0= within` |
| Memory | `@ ! c@ c! l! +! erase cells cell+ here allot , /string` |
| Text and execution | `' ['] execute token parse-name [char] s" compare number?` |
| Compilation | `[ ] compile, execute, lit, :HEADER` |

`/` is signed division, `not` is bitwise inversion, and `within` uses unsigned
interval arithmetic. These names describe the implemented subset rather than
an ANSI conformance claim.

### Assembler and control flow

The assembler uses postfix operands: `dst src mov,`, `reg n #mov,`, and
`disp [reg]` for memory operands. `call,`/`jmp,` take register operands;
`#call,`/`#jmp,` emit relative branches. Sized moves, integer operations, x87
emitters, and scalar SSE moves are included in `asm.f`.

The host supplies stored `'c` and `'code`; the target supplies compatible cursor
accessors. `'c` is the cursor offset from the current code base, and `to 'c`
updates the native cursor. `code-origin` reports the running image's base.
`assembly-origin` reports the output image's base during rebuilding.

Control references are absolute code addresses held on the data stack.
`mark` returns the cursor address. `patch` emits a forward jump and returns its
end address; `resolve` writes the displacement at `ref - 4`. `if`/`else`/`then`,
`begin`/`again`/`until`/`while`/`repeat`, counted loops, and case compilation use
this convention in both the bootstrap kernel and shared assembler. `case`
places a zero sentinel below pending `endof` references. Machine return
addresses are never rearranged to hold compiler references.

Counted-loop indices and limits live on the runtime return stack. `i`/`i'`
access the inner index/limit; `j`/`j'` access the outer pair. `unloop` discards
the inner pair before an early `exit`. `+loop` tests whether the limit was
crossed. A zero-trip `?do` is not implemented.

`offset`, `offset6`, and `offset7` parse names during compilation, then calculate
`target - instruction-end` when the assembler fragment runs. Their instruction
lengths are 5, 6, and 7 bytes respectively. ANSI host adapters invoke the same
assembler conventions; host control-word compatibility belongs in `ansi.f`.

## Runtime ABI

| Register | Role |
| --- | --- |
| `rax` | Cached top of the data stack; syscall number and return value. |
| `rbx` | Runtime code base. |
| `rbp` | First free data-stack cell; stack grows upward. |
| `rsp` | Native call/return stack, shared with Forth return-stack values and loop state; grows downward. |
| `r12` | Absolute emission cursor, in permanent code or scratch. |
| `r13` | Runtime header/data base: `rbx + |HDROFF|`. |
| `r14` | First free dictionary entry. |
| `r15` | Source pointer loaded at startup; `>SOURCE` tracks the active source frontier. |
| `rcx`, `rdx`, `rsi`, `rdi`, `r8`–`r11` | Working registers; also used by Linux syscall arguments. |

Push stores the old `rax` at `[rbp]` and advances `rbp` by 8. The next stack item
is `[rbp-8]`. Drop loads it into `rax` and subtracts 8 from `rbp`. Return-stack
operations must remain balanced around native calls and returns.

`sys6` takes six argument cells followed by the syscall number in TOS. It loads
Linux arguments into `rdi`, `rsi`, `rdx`, `r10`, `r8`, and `r9`, executes the
syscall, consumes the six cells, and leaves the result in `rax`. The `sys_read,`,
`sys_write,`, `sys_open,`, `sys_mmap,`, and other wrappers supply padding and
syscall numbers. This is the Linux syscall ABI; C calls use a different ABI.

`start` recovers the code base and passes Linux's arguments and loader finalizer
to `__libc_start_main`. Libc initializes the process and calls `start-firth`,
which records `argc`/`argv`, derives the loader-table pointer from the runtime
header, switches stacks, restores the emission/dictionary cursors, and calls
the xt in `'MAIN`. The standalone static bootstrap smoke uses the same Firth
entry without libc when its import slot is zero.
The normal main installs the CLI reader and error hook
before entering `quit`/`refill`. The reader hook replaces the saved TOS duplicate
with a byte count; `cli-accept` accounts for that convention so the full data
stack survives input boundaries.

## ELF and memory layout

The normal executable is little-endian x86-64 ELF64 `ET_EXEC`, with ten program
headers: seven `PT_LOAD` segments, `PT_PHDR`, `PT_INTERP`, and `PT_DYNAMIC`.
It uses the glibc loader at `/lib64/ld-linux-x86-64.so.2`, imports
`__libc_start_main`, `dlopen`, `dlsym`, `dlclose`, and `dlerror` from `libc.so.6`,
and has no section table. The ELF header, program headers, interpreter path,
undefined symbols, dynamic strings, hash, relocations, and dynamic table occupy
the first file page; code starts at file offset
4096. Used code, dictionary, and source bytes are each padded to a page, followed
by a fresh data-header page, empty scratch page, and sanitized allocated data.
Stacks and unused segment capacity are zero-fill
memory reservations, not full copies in the file.

The preferred layout below uses 4096-byte pages. These are ELF/header mapping
values, not addresses embedded in generated instruction operands.

| Region | Preferred virtual address | Reserved capacity | Permissions |
| --- | --- | --- | --- |
| ELF and loader metadata | `0x00400000` | 4 KiB | Read/write |
| Code | `0x00401000` | 10 MiB | Read/write/execute |
| Dictionary | `0x00e01000` | 2 MiB | Read/write |
| Source | `0x01001000` | 10 MiB | Read/write |
| Data stack | `0x01a02000` | 2 MiB | Read/write |
| Return stack | `0x01c03000` | 2 MiB | Read/write |
| Header, scratch, data | `0x02005000` | 20 MiB | Read/write/execute |

Gaps between these mappings are unmapped. The layout formula leaves a third
2 MiB stack-sized gap before data; the normal image does not map or use a
signal stack there. `|HDROFF|` is `0x01c04000` bytes from code base to header.

Within data, the first page holds the runtime header, the second is executable
scratch, and allocations begin at offset 8192. There is no shadow-header page.
Data and return stacks use `DS0` and `RS0`; the older `SP0` and `RP0` field names
are separate reserved cells, not aliases.

The loader fills five import cells at header offset `ELF-IMPORTS` (1024).
The first is `__libc_start_main`; the remaining four are the `LIBDL` table.
Saved import cells and the saved `LIBDL` pointer are zero. Startup computes
`LIBDL` as `r13 + ELF-IMPORTS + 8`, and the loader resolves the import cells for
each process. Native rebuilding creates fresh metadata and a clean data header,
so resolved addresses and ASLR do not affect the saved image. Its temporary
16 KiB output buffer separates the ELF page, data-header page, zero-padding
page, and a workspace reused for dictionary entries and sanitized data pages.

`org,` emits RIP-relative address calculation using its offset within the
**output** image. Startup therefore obtains the code base where ELF loaded it,
even when `start` follows emitted constants. `[']` captures code references
relative to RIP and recovers their signed xt against the runtime base. String
addresses are emitted as offsets from that base. No instruction decoder or
post-compilation code relocation pass is used. Saved header address fields
still describe the selected ELF mappings; moving an image requires changing
that metadata as well as its ELF addresses.

### Header fields

Offsets below are bytes from `r13`. `const.f` is the authoritative list.

| Offset | Field | Current meaning |
| --- | --- | --- |
| 0 | `LIBDL` | Runtime pointer to the four resolved dl* slots; zero in saved images. |
| 8, 16 | `ARGC`, `ARGV` | Process arguments captured at startup. |
| 24, 32, 40, 48 | `#DS`, `SP0`, `#RS`, `RP0` | Reserved legacy stack fields. |
| 56 | `#CODE` | Code capacity. |
| 64 | `'CODE` | Initial absolute permanent-code append cursor. |
| 72 | `>CODE` | Reserved code-offset field; live emission uses `r12`. |
| 80, 88, 96 | `#DATA`, `'DATA`, `>DATA` | Data capacity, base, allocation offset. |
| 104 | `#DICT` | Dictionary capacity. |
| 112 | `'DICT` | Initial absolute dictionary append cursor. |
| 120 | `>DICT` | Serialized dictionary byte length. |
| 128, 136, 144 | `#SOURCE`, `'SOURCE`, `>SOURCE` | Source capacity, base, retained byte count. |
| 152 | `>LAST` | Absolute address of the newest dictionary entry. |
| 160, 168 | `#TIB`, `'TIB` | Current input length and address. |
| 176, 184, 192 | `>IN`, `#IN`, `IN>` | Next parse offset, token length, token start offset. |
| 200, 208 | `#LINE`, `'LINE` | Parser line bookkeeping; `'LINE` holds an input offset. |
| 216, 224 | `#SCRATCH`, `'SCRATCH` | Scratch capacity and address. |
| 232 | `>SCRATCH` | Saved absolute permanent cursor while scratch is selected; zero otherwise. |
| 240 | `'MAIN` | Entry word's code-relative xt. |
| 248, 256 | `>ACCEPT`, `>LOOKUP` | Reader and lookup xts. |
| 264, 272 | `>NUMBER,`, `>COMPILE,` | Literal and call-compilation xts. |
| 280, 288 | `>EXECUTE`, `>ERROR` | Immediate-dispatch and error xts. |
| 296 | `>CALL` | Cursor after the last emitted call; used by the explicit `tailcall` helper. |
| 304, 312 | `DS0`, `RS0` | Initial data-stack pointer and return-stack top. |
| 320–360 | `PENDING-HOOKS` | Six staged hook replacements in reader/lookup/number/compile/execute/error order. |
| 448 | `#BUILD-SOURCE` | Embedded canonical source-package length. |
| 512, 520, 528 | `BUILD-CODE`, `BUILD-DICT`, `BUILD-END` | Current rebuild's code base, dictionary start, code end. |
| 608, 616 | `FIND-NAME`, `FIND-LENGTH` | New-build dictionary search workspace. |
| 632, 640 | `OUTPUT-HEADER`, `OUTPUT-FD` | Temporary ELF/header buffer and output descriptor. |
| 648, 656 | `OUTPUT-OFFSET`, `OUTPUT-INDEX` | ELF segment file offset and program-header index. |
| 664 | `BUILD-OUTPUT` | Runtime pointer to the rebuild destination path. |
| 672 | `IMAGE-DICT` | Immutable dictionary frontier before transient CLI definitions. |
| 680, 688 | `STAGED-SOURCE`, `STAGED-LENGTH` | Optional temporary canonical-source staging buffer and byte length. |
| 696 | `VOLATILE-DATA` | Data-relative linked list of ranges cleared in saved output. |
| 704 | `SNAPSHOT` | Temporary flag selecting live-image serialization. |
| 1024–1063 | `ELF-IMPORTS` | Five loader-resolved import cells; zero in saved images. |

The saved header is constructed afresh. Process arguments, pending hooks,
rebuild workspace, and other transient state are not copied from the parent.

## Native rebuild and reproducibility

`rebuild` compiles the **embedded** canonical sources. It does not reread edited
`.f` files from disk. Use `sf build.f` for changes to the base compiler; use the
native `extend` path below to append extension sources to a base or extended image.

The builder records fresh code/dictionary frontiers, reserves xt zero, resets
data allocation to 8192, and directs evaluation to the source package. New
positive data reservations are initialized afresh, so compiler storage does not
inherit stale bytes from the parent image. The output path lives in a separate
temporary mapping while compiler data is initialized. New
entries become visible as compilation proceeds. At `build-finish`, it writes
only the new code and dictionary, rebases signed dictionary xts, constructs
fresh headers, and copies the canonical source prefix into the output.
Compilation order resolves code references within the new build. The running
parent's code is not copied or repaired into the child.

The output retains source-initialized data and the registry of volatile ranges.
Compiler workspace, floating conversion caches, FFI targets, and debugger state
are cleared in output copies. Rebuilds compile the canonical package rather
than preserving later interactive definitions; use `save` for live development.

## Live image development

Runtime definitions append their code and dictionary entries immediately, and
their names and documentation remain in the internal source segment. `save`
serializes that live state without compiling or replaying the input history:

```sh
./firth
```

```forth

\ Return an answer retained in the next image.
: answer
    42 ;

\ Keep mutable application state across image restarts.
7 value counter

s" firth.next" save
```

Run `./firth.next 'answer . counter . bye'` to print `42 7`. Saving returns to
the current session. The saved executable starts at the normal CLI with empty
data and floating stacks; it does not rerun old `run`, `save`, or other input
commands. Constants, values, variables, allocated data, source comments, and
dictionary shadowing survive. The saved source length is the complete retained
segment; `#BUILD-SOURCE` still identifies the separate clean-rebuild package.
Use `save` again to carry live definitions into subsequent generations.

Snapshots preserve the running image's mapping layout, including when that
image was loaded at a shifted origin. Pointers within the image therefore keep
their meaning. This does not relocate arbitrary application pointers if someone
later edits the ELF mapping addresses. Stacks, scratch contents, open files,
foreign allocations, and an interrupted computation are not resumed.

`volatile ( address length -- )` registers allocated data that must be zero in
saved output. Register application-owned process handles or foreign addresses
this way; external resources must be reopened by the new process. Firth marks
its own compiler/CLI workspace, floating conversion buffers, per-wrapper FFI
caches, and debugger state automatically. Saving clears copied output pages,
preserving the running process's caches, handles, and active breakpoints.
Breakpoint instructions are restored in the saved code. Continue or abort a
stopped debugger before saving. Original `.f` files are unnecessary for saving,
restarting, locating definitions, or continuing image development.

## Verification

Run the SwiftForth oracle from the repository root:

```sh
sf tests/image.f    # full suite: currently 710 checks
sf tests/elf.f      # bootstrap/production ELF and library checks: 6 checks
sf tests/abc.f      # self-compilation, library, and CLI checks: 26 checks
sf tests/extended.f # native extension, developer, and snapshot checks: 571 checks
sf tests/devel.f    # same native extension/developer oracle: 571 checks
```

The oracle's nested host builds use `/usr/local/bin/sf`. ELF tests also need
`cc`, libc, and the system loader at `/lib64/ld-linux-x86-64.so.2`. Test executables,
shared-library fixtures, input, and logs live in private temporary directories;
tests do not overwrite the repository's executables or shared library.

The full suite covers token dispatch, numeric literals, recursion and early
visibility, multiple returns, shared labels, fallthrough definitions, blank-line
context selection, defining words, shared control flow and nested loops/cases,
assembler encodings, recompilation of kernel/assembler/ALU, byte-identical
serialization, the production build, and CLI input/output/error handling.
Library checks cover six integer arguments, constructor and TLS initialization,
stack alignment through nested Firth calls, caller-clobbered registers, libc's
`getpid`, libm symbol lookup, `dlclose`, and loader failures. A, B, and moved B
run these calls before rebuilding in the same process; C runs them independently.

Extension checks start with the base native compiler, build an extended image,
compare floating results with SwiftForth, then bake real C bindings and run them
in fresh processes, rebuilt images, and moved ELF mappings. The generated C
fixture covers integer/FP registers, stack overflow arguments, narrow/128-bit
returns, guarded aggregate widths 1 through 17, void calls, full-width pointer
returns, promoted variadic doubles, x87 preservation, and malformed declarations.
It checks SSE spill rollback, native stack alignment through nested wrappers,
repeated cached calls, the 32-argument boundary, and rejection of argument 33.
CLI checks also verify recovery after unknown words in arguments, stdin, files,
and unfinished definitions, including stack resets and subsequent input.
Developer checks compare real assembler emissions with decoded lengths and
mnemonics, inspect embedded source, test bounded disassembly against a guard
page, and exercise one-shot breakpoints, native stepping, stopped-stack
inspection, continuation, cancellation, and debugger error recovery. These run
again after a byte-identical rebuild and after moving the ELF mappings.
Live-image tests independently count source-segment lines from the saved ELF,
retain runtime definitions, values, floating data and image pointers, clear
volatile ranges across page boundaries, reopen hot FFI bindings, and save an
armed breakpoint without carrying its patch into the new process. Saved images
can be saved again without replaying their command history.

For A -> B -> C:

1. SwiftForth writes seed A using the shared host library.
2. A compiles and writes B entirely in native Firth.
3. B compiles and writes C entirely in native Firth.
4. SwiftForth validates all three ELF layouts and compares the complete B and C
   files byte for byte, without normalization.
5. B and C execute `selftest bye` successfully.
6. The oracle shifts B's mappings by 256 MiB, updates only ELF metadata and
   saved header pointers, executes it, and requires its rebuilt output D to
   match C exactly. Instructions, dictionary entries, and source stay untouched.

The fixed point is **B = C**; the host seed intentionally has a different layout.
A normal production `firth` likewise rebuilds to an identical executable.

## Native extended image

Keep the base bootstrap unchanged. Build the extensions using an existing native
compiler:

```sh
sf build.f
./firth-kernel 's" extended.f" run'
./firth '20.5 21.5 f+ f. cr bye'
```

Only the first command uses SwiftForth. `extended.f` asks the base executable to
package `fmath.f`, `ffi.f`, and `devel.f`, and rebuild to the official `./firth`. The files are
compiled from source by native Firth; they are absent from seed A and base B.
For another destination, run the words directly:

```sh
./firth-kernel 's" fmath.f" extend s" ffi.f" extend s" devel.f" extend s" custom-firth" rebuild'
./custom-firth 's" custom-firth.next" rebuild'
cmp custom-firth custom-firth.next
```

`extend ( path-a path-n -- )` reads and stages a file without executing it. It
appends that source before the final `build-finish`, inserting blank separators.
The staging buffer keeps the current input and dictionary names intact. At
rebuild, transient CLI dictionary entries are discarded before installing the
new canonical package; source dependencies must be included in that package.
Extensions become available in the newly generated executable. Their source
is embedded, so later rebuilds need neither the original files nor SwiftForth.
Adding a file again appends another copy; start from the base compiler when
replacing an extension's source. The package must fit the source reservation.

`firth-raylib.f` packages the raylib runtime onto `./firth` and writes
`./firth-raylib`. Example programs stay separate sources. `run` compiles one,
and `example-end` runs its `example` word. Set `example-no-run` first when a
session should compile examples without opening windows.

```sh
./firth 's" firth-raylib.f" run'
./firth-raylib 's" raylib/examples/core/core_basic_window.f" run'
./firth-raylib 's" firth-raylib.next" rebuild'
cmp firth-raylib firth-raylib.next
```

`firth-haiku.f` packages the salon compiler and raylib player onto
`./firth-raylib` and writes `./firth-haiku`. Haiku programs stay separate
sources. `haiku` shows one file, `salon` plays a directory, `samples` exports
hidden-window PNGs, and `play` selects a file, a directory, or a URL.
`haiku-frames` limits a showing; zero runs until quit. `dwell` is the
slideshow interval.

```sh
./firth-raylib 's" firth-haiku.f" run'
./firth-haiku 's" haiku/samples/minimal.forth" haiku'
./firth-haiku 's" firth-haiku.next" rebuild'
cmp firth-haiku firth-haiku.next
```

`firth-rdna.f` packages the RDNA 3.5 backend onto `./firth-raylib` and
writes `./firth-rdna`. That image has the gfx1151 assembler, the AMDHSA
writer, and the HSA queue. SwiftForth words those sources expect live in
`compat/core.f` and `compat/host.f`; `rdna/compat.f` contains only the DRM preload
helper. `RDNA.md` describes the runtime.

```sh
./firth-raylib 's" firth-rdna.f" run'
./firth-rdna 's" firth-rdna.next" rebuild'
cmp firth-rdna firth-rdna.next
```

`firth-haiku-rdna.f` packages the native haiku compiler onto `./firth-rdna`
and writes `./firth-haiku-rdna`. The same haiku sources compile to gfx1151
machine code instead of GLSL. `haiku` shows one file and `salon` plays a
directory.

```sh
./firth-rdna 's" firth-haiku-rdna.f" run'
./firth-haiku-rdna 's" haiku/samples/minimal.forth" haiku'
./firth-haiku-rdna 's" firth-haiku-rdna.next" rebuild'
cmp firth-haiku-rdna firth-haiku-rdna.next
```

`firth-shady.f` packages the TrueType reader and the Slug renderer onto
`./firth-haiku-rdna` and writes `./firth-shady`. Paths are counted strings.
`SHADY.md` describes the checks, the pictures, and the haiku crawl.

The image oracle builds these optional layers in its private directory and runs
the font-independent native assertions in `tests/shady.f`. These cover CPU
coverage, atlas serialization, grid placement, scalar branch fixups, and kernel
emission without loading raylib or ROCr. It also requires a byte-identical
self-rebuild of the complete Shady image. The compatibility layer clears
resolved `leave` references so compilation addresses do not remain in saved
data. GPU coverage comparisons and window smoke checks are separate commands
documented in `SHADY.md`.

```sh
./firth-haiku-rdna 's" firth-shady.f" run'
./firth-shady 's" /usr/share/fonts/TTF/DejaVuSans.ttf" slug-check bye'
```

### Native library packages

`firth-host.f` stages `compat/core.f`, `compat/host.f`, and `compat/io.f` onto
the official `firth`. This common image provides locals, counted loops, file
helpers, exceptions, deferred words, C callbacks, mmap, and unsigned field/output
helpers. It has no raylib, HSA, or GPU dependency. Raylib and RDNA reuse the same
compatibility sources rather than carrying copies. Resolved loop references
and saved locals-parser pointers are cleared after use, including builds from
a moved image. Callback stacks and saved catch-frame pointers are process-local.
An uncaught throw prints a diagnostic and exits with status 1.

The four independent library recipes use this common parent:

| Recipe/image | Native sources | Runtime library |
| --- | --- | --- |
| `firth-curl.f` / `firth-curl` | `curl/` | `libcurl.so.4` |
| `firth-gguf.f` / `firth-gguf` | `gguf/` | Linux file/mmap syscalls |
| `firth-sqlite.f` / `firth-sqlite` | `sqlite/` | `libsqlite3.so.0` |
| `firth-fuse.f` / `firth-fuse` | `fuse/` | `libfuse3.so.3` |

`make` builds these images; bindings resolve their libraries lazily. Their
directory READMEs describe raw APIs and ordinary Firth commands. Curl includes
the easy API, original option constants, checked counted-path downloads, and
native dependency staging. SQLite uses one cell per 64-bit integer and the
independent float stack for doubles. GGUF includes checked v3 parsing, separate
contexts, split-file manifests, and a counted-path dump command. FUSE includes
guarded API 31 callbacks, a configuration filesystem, and serial library/epoll
foreground drivers.

`firth-gguf-rdna.f` is optional and builds onto `firth-rdna`, adding file helpers,
the same GGUF reader/manifest code, and `gguf/gguf-gpu.f`. It supports owned
staging and retained mapped tensor views. It does not implement inference.

`tests/libraries.f` builds each CPU package in the image oracle's private
directory. Native tests exercise curl `file://` callbacks without networking,
SQLite values and exec callbacks, 517 malformed GGUF files plus contexts and
split manifests, and the FUSE layout/lifecycle/46-callback C header oracle.
Each image must execute from shifted ELF addresses and rebuild byte for byte
after library calls in that process. The suite needs installed curl, SQLite,
and FUSE 3 libraries; the FUSE oracle also needs development headers,
`pkg-config`, and `cc`. It performs no mounts or GPU dispatches. GPU handoff and
mounted FUSE checks are separate optional integrations.

Locals and callback dispatch use one Forth thread. The callback adapter supports
six integer/pointer C arguments and one integer result, with guarded Forth
handlers responsible for translating exceptions to the library's error return.
Concurrent and reentrant callback policies are unsupported.

### Floating-point words

`fmath.f` uses the eight x87 registers as an independent float stack. Memory and
compiled constants use 64-bit doubles; `sf@`/`sf!` convert single precision and
`df@`/`df!` are explicit double accessors. Keep at most eight live float values.

The module supplies floating stack operations, arithmetic, comparisons, x87
constants, classification, rounding, `s>f`, `f>s`, `>float`, `fliteral`,
`fconstant`, `fvariable`, `floats`, `float+`, `falign`, `faligned`, `fdepth`,
`fclear`, and `f.`. Floating variables have eight-byte alignment. Decimal tokens containing
a decimal point or an E/D exponent are floating literals; an exponent marker
without following digits denotes exponent zero, as in `42e`. `f>s` truncates
toward zero while preserving the rounding mode. `f.` prints seventeen significant
digits and a trailing space. Conversion and formatting lazily resolve `strtod`
and `snprintf`; their process addresses are never saved in the executable.

```forth

\ Return a compiled floating constant.
42.5 fconstant answer

\ Add the constant to a floating argument.
: add-answer
    answer f+ ;

1.5 add-answer f. cr
```

### Signature-driven C bindings

`library name dll-name so-path` selects a library. The first two names preserve
the existing binding-file syntax; only the shared-library path controls loading.
`function: name ( arguments -- result )` defines a wrapper for that C symbol.
Without a library selection, lookup uses `RTLD_DEFAULT`. Interactive and `run`
input must put a declaration's complete signature on one line.

| Signature token | Representation |
| --- | --- |
| `n`, `a` | Cell-sized integer or pointer on the data stack. |
| `i`, `u` | C 32-bit integer; signed/unsigned extension on return. |
| `%f` | Single-precision C argument/result on the float stack. |
| `%%d` | Double-precision C argument/result on the float stack. |
| `{N}` | N-byte aggregate of INTEGER-class fields, passed by a data-stack pointer. |
| `{%N}`, `{%%N}` | Homogeneous float/double aggregate, N a multiple of 4/8. |
| `d` as result | 128-bit integer, returned as low then high data-stack cells. |
| Empty result | Void; the consumed arguments are removed and lower cells survive. |

For example:

```forth

\ Select the system math library.
library math math.dll libm.so.6

\ Bind the C double cosine function.
function: cos ( %%d -- %%d )

0e cos f. cr
```

Argument order within each Firth stack follows the signature. Aggregate returns
require a destination buffer pushed before the other data arguments and leave
that buffer on top. Wrappers use the System V GP and XMM registers, spill overflow
arguments to the C stack, support hidden aggregate return pointers, and preserve
lower data and x87 values. Odd INTEGER aggregates use exact byte widths.

Bindings included through `extend` are baked as source/data offsets, not resolved
C pointers. On first call in each process, a wrapper opens its library and
resolves its symbol into two zero-initialized cache cells. Libraries are retained
for the process lifetime. Rebuilding after calls, restarting under ASLR, and
moving ELF mappings preserve valid bindings and byte-identical compiler images.

Limits are 32 arguments, eight scalar floating arguments, 255-byte names/paths,
and aggregate sizes from 1 to 4096 bytes. Mixed-field aggregate layouts, packed
misaligned fields, SSEUP/native vector types, long-double/complex signatures,
Firth callbacks, and automatic variadic promotions are not implemented. Variadic
calls must declare every argument with its actual promoted type. The compiler
and lazy resolver are single-threaded.

## Developer tools

`devel.f` compiles inside native Firth and is included in the official `firth`.
It uses the byte decoder from `~/forth/native/forth.f`, adapted to `asm.f`'s
integer, SSE, and x87 encodings. It reads the actual executable bytes, including
patches. There is no LLVM dependency or external disassembler process.

| Word | Behavior |
| --- | --- |
| `locate name` | Print the internal source line, preceding comments, and definition through the next blank line. |
| `where name` | List exact source-token references, excluding comments and string contents. |
| `see name` | Disassemble a named body, starting a sixteen-instruction page. |
| `dasm` `( address -- )` | Start a disassembly page inside compiled code. |
| `dasm-range` `( address length -- )` | Start disassembly within an explicit byte range. |
| `more` | Continue the current disassembly page within its saved bounds. |
| `dump` `( address length -- )` | Print exact sixteen-byte hex/ASCII rows, including short final rows. |
| `depth`, `.s` | Count or display live data-stack cells without consuming them. |
| `break name`, `unbreak name` | Plant or remove a one-shot breakpoint at a named entry. |
| `break-at`, `unbreak-at` `( address -- )` | Plant or remove a breakpoint at an explicit instruction address. |
| `breaks`, `unbreak-all` | List or remove the sixteen available breakpoint slots. |
| `trap` | Stop explicitly, retaining the interrupted machine context. |
| `regs`, `trap.s` | Inspect principal registers or the interrupted data stack while stopped. |
| `trap-registers` `( -- address )` | Address Linux's saved general-register array while stopped. |
| `cont` | Restore the interrupted registers and floating state and continue. |
| `step` | Execute one machine instruction and stop again using the processor trace flag. |
| `abort-trap` | Abandon the interrupted computation and return to the main CLI. |
| `traps-on`, `traps-off` | Install SIGTRAP handling or restore the previous disposition. |
| `system` `( a -- i )` | Run a NUL-terminated command with libc `system` and leave its status. |
| `$` | Immediate. Copy the rest of the line and pass it to `system`. |

For example:

```sh
./firth 'locate dup'
./firth 'see bye'
./firth '$ echo hello'
printf 'regs\ntrap.s\nstep\ncont\n' | ./firth ': answer 1+ ; [ break answer 41 answer . cr bye'
```

`$` is immediate, so quote it for the outer shell. It skips the spaces that separate it from the command, copies through the end of the line, and leaves the status from `system` on the stack. Tokens after `$` on that line are part of the command.

Named inspection and breakpoint commands are immediate: they parse the next
token and finish pending scratch work before inspection. Disassembly stops at
the next distinct named address or an explicit range boundary, rather than the
first return. Shared labels and early returns therefore remain visible. These
are display boundaries, not a claim that each definition owns a separate body.
Unsupported, truncated, or overlong encodings appear as individual `db` bytes.
The decoder never reads past its supplied range. Memory dump ranges and explicit
breakpoint instruction boundaries remain the programmer's responsibility.

Locations are one-based physical line numbers from the start of `'SOURCE`,
across the entire retained source segment. Filenames, module boundaries, and
the current `'TIB` do not reset numbering. `locate` includes the contiguous
backslash comment block immediately preceding the definition, while reporting
the definition's own line. `where` uses the same line numbers and searches
source spellings, including shadowed definitions; it is not a dynamic call graph.

The SIGTRAP debugger uses separate data and return stacks and preserves the
interrupted scratch fragment, parser state, dispatch hooks, signal mask, and
kernel-saved floating state. A hit restores the original instruction before
continuation. Other breakpoints are suspended during inspection and rearmed on
`cont`. Definitions made in the stopped CLI are temporary and disappear on
continuation; ordinary data-memory edits persist. Unknown debugger words reset
the debugger's stacks while preserving the suspended computation. EOF or `bye`
exits the process. Stepping is at machine-instruction granularity, including
calls and returns. SIGSEGV, SIGILL, and arithmetic fault recovery are not
installed. Breakpoint patches, signal contexts, and handler installation are
never saved into rebuilt executables.

## Current limits

The working implementation also has these bounds:

- Source retention consumes a fixed 10 MiB reservation; code, dictionary, data,
  and scratch have the fixed capacities above.
- The compiler provides selected Forth words, not full ANSI Forth conformance.
  Host compatibility workarounds belong in `ansi.f`.
- Unknown CLI words reset stacks and resume input; I/O failures still exit.
  Header rollback, general fault recovery, and protected committed-code
  snapshots are not implemented. Guard gaps do not provide a recovery handler.
- Code and the data/scratch mapping are writable and executable. Page sealing
  and comprehensive stack/allocation bounds checking are not implemented.

## Native editor and debugger

Build with `make firth-editor`, then run `./firth-editor editor` from the repository
root. The image extends `firth-shady`; `editor-font ( path-a path-n -- )` selects a
monospace TrueType font instead of the default DejaVu Sans Mono. It builds an ASCII
atlas with Shady's analytic Slug coverage and draws it through raylib. Opening the
editor requires a display and raylib, but no RDNA device or HSA initialization.
The build writes `firth-editor.next` and renames it over `firth-editor`, allowing
a running editor to keep using its existing executable until restarted.

The window shows source, data/return/floating stacks, all general registers and
RIP, data memory, direct call edges, breakpoints/watches, session transcript, and
a persistent REPL line. Source and transcript occupy the main workspace, side by
side at widths of 2600 pixels or more and vertically stacked below that. Drag
the divider to change their proportions (20–80%). The right sidebar contains
memory, call flow, and breakpoints alongside a narrow column of registers and
three independently labelled stack panels. The minimum window is 1400×1000.
There is no separate application banner. The source panel's footer shows editor
mode, document name, dirty state, and stopped state. The persistent REPL input
belongs to the transcript panel's footer and follows its width when resized.
Both footers are 26 pixels high and share a text baseline in side-by-side mode.
A single bottom status line contains the key guide and operation feedback.
`bye` in the REPL releases the window texture, closes the window, restores the
previous timer and terminal input/output, clears the editor debugger hook, and
exits the process successfully;
this also works from a suspended debugger command. `:q` continues to close just
the editor window and return to the terminal REPL.
The editor initially opens the complete retained system source at `main`, with
its direct call map already populated. Transcript output wraps at word boundaries;
only words wider than a panel are split. Scrollback counts visible wrapped rows
and reflows on resize without changing exported transcript bytes. Source keeps
physical lines intact and scrolls horizontally to follow the cursor.
Floating values are shown as exact 80-bit hexadecimal values, ST0 first. Register values at a running REPL are input-boundary snapshots;
a stopped program shows its actual kernel-saved context. Stack slices can be
scrolled with Ctrl-PgUp/PgDn or the mouse wheel. Memory, call-flow, transcript,
and breakpoint/watch panels also scroll with the wheel. Click source to position
its cursor, or click the REPL to focus it. Tab switches source/REPL focus; Escape leaves insert, command,
or search mode without closing the window.

Switching from source to the REPL (Escape then Tab, or clicking the transcript's
input footer) automatically compiles a snapshot of edits before giving the REPL
focus. New words are immediately callable there. A fresh working file is evaluated
in full; subsequent switches without edits skip evaluation. The system-source
view starts as already compiled and evaluates only changed scratch-separated
source units. Matching unchanged units, including startup effects, are skipped;
blank lines inside strings or parenthesized comments remain inside their unit.
Compilation tracks live revisions separately from saving: saving does not imply
compilation, and automatic compilation does not save files. Undoing an evaluated
edit causes the restored source to be compiled on the next switch.

A failed compilation keeps source focus and reports its diagnostic in the
transcript; fix the source and switch again to retry. Native Firth publication
and shadowing still apply: already emitted definitions are not rolled back,
existing machine calls are not rewritten, and deleting text does not remove an
old dictionary word. The explicit `:eval` command still evaluates the whole
current buffer. Automatically compiled lines are retained in command history.

Source supports vi motions `h j k l w b 0 $ gg G`, counts on ordinary motions,
`i a o O`, `x dd yy p`, `/pattern n N`, `u`, and Ctrl-R. An insert session is one
undo group; normal edits have separate groups. Undo/redo restores text and cursor,
tracks the saved revision, and discards the redo branch after a new edit. Buffer
contents are preserved byte for byte, including UTF-8, but motions are byte based
and the initial renderer displays printable ASCII. This is a vi-style subset,
not a Vim implementation. Documents are limited to 4 MiB.

Editor commands start with `:` in source normal mode:

| Command | Operation |
| --- | --- |
| `:help` | Print commands into the scrollable transcript. |
| `:e path`, `:e! path` | Open a file; `!` explicitly discards dirty text. |
| `:w [path]`, `:wq`, `:q`, `:q!` | Save or close; closing returns to the same terminal REPL. |
| `:eval` | Compile document lines through the native REPL, ending with a blank line. |
| `:source`, `:word name`, `:locate name` | Browse all retained source or jump to a documented definition. |
| `:line N`, `:N`, `NG` | Jump to one-based physical line N in the current buffer. |
| `:where name` | Index exact source references and select the first occurrence. |
| `:next`, `:prev`, `n`, `N` | Move forward/backward through indexed references, wrapping at either end. |
| `:calls name`, `:callers name` | Cache actual direct calls/tail calls out of or into a definition. |
| `:b name`, `:bc name`, `:clear` | Enable/clear source breakpoint markers and native one-shot traps. |
| `:data name`, `:target name` | Jump to a named allocation in memory without executing its getter. |
| `:data offset`, `:map address` | Inspect allocated data by decimal offset or absolute native address. |
| `:data-words [filter]`, `:data-source [name]` | Browse the data dictionary or open an allocation's source declaration. |
| `:volatile name`, `data-volatile` | Mark a named allocation volatile, or mark the latest data entry in postfix declaration style. |
| `:follow`, `:back` | Follow the selected data cell's native pointer, or return to the previous viewport. |
| `:graph [name]`, `:graph-back`, `:graph-fit`, `:graph-refresh`, `:text` | Explore call/data edges, refresh their snapshot, or return to source. |
| `:watch name [length]`, `:unwatch name` | Watch an allocation (or prefix), open its memory, or clear overlapping watches. |
| `:watch offset length`, `:unwatch slot` | Add/remove a numeric data-range watch; slots start at zero. |
| `:watch-toggle slot`, `:watch-mode slot mode` | Enable/disable a watch; mode 1=change, 2=read, 4=write, 6=read/write. |
| `:history`, `:replay first [last]` | List command IDs or reexecute an inclusive original history range. |
| `:history-write path`, `:log-write path` | Export replayable commands or the complete transcript. |

While the editor is open, the native REPL words `locate name` and `where name`
navigate the source panel instead of printing terminal listings. `locate` places
the cursor on the definition line with its documentation above it, updates the
selected word and call map, and focuses source. A definition line already present
in the current document is selected in place, including newly compiled session
words in an unsaved buffer; document identity, edits, undo history, and filename
are preserved. Replacing the buffer still requires clean source. Navigation errors
(including invalid source locations, stale references, and invalid line numbers)
are caught and reported in the REPL without exiting the editor.
`where` indexes exact tokens in
a snapshot of the complete retained source, including definition tokens while
excluding comments, quoted strings, and longer names. The selected token is
highlighted, and the status line reports its occurrence number and total. Use
`n`/`N` in source normal mode, `:next`/`:prev`, or `where-next`/`where-prev` in the
REPL to traverse the matches. Rerun `where name` to include subsequently compiled
source. Edits invalidate cached offsets; navigation refuses stale offsets and
protects unsaved text. Starting `/pattern` returns `n`/`N` to substring search. Entering `/` followed by Enter
reuses the previous pattern and advances to its next match, wrapping at the end.
`N goto-line` is also available from the REPL. Invalid line numbers leave the
cursor unchanged. Outside the window, `locate` and `where` keep their original
terminal behavior.

Paths in editor commands are single tokens. Saving writes an exclusive sibling
`path.firth-save`, preserves existing access permissions, flushes it, and renames
it over the destination. Failed reads retain the document and journals; failed
saves retain dirty text and the original file. An existing sibling is never
overwritten. Source browsing protects dirty text. `:source` followed by `/pattern`
searches the complete retained source; `:word` moves the cursor to a documented
definition in that same complete source buffer. `:eval` emits new definitions,
so normal Firth shadowing and scratch/blank-line semantics apply. `run` also feeds selected files through the
editor's native reader and returns to the window at EOF.

The source gutter displays `*` for an enabled breakpoint and `o` for a disabled
or consumed breakpoint. Left-click the gutter to add or toggle a breakpoint;
right-click to remove its marker and trap. F9 applies the same toggle to the
cursor's containing definition. The breakpoint/watch sidebar provides the same
on/off and clear controls. Markers follow document identity and revision rather
than stale byte offsets, and recompiling the same definition retargets its marker
to the new native code. The native compiler retains definition locations, not
instruction-to-line mappings: a click in a definition's body sets the breakpoint
at its definition line and first instruction. Changed definition headers must be
compiled before they can resolve. Breakpoints stop once per enable; a hit keeps
its disabled marker for easy re-enabling. Terminal `break`/`unbreak` operations
are reflected in the UI. F5 continues, F10 executes one native instruction, and
F6 abandons the interrupted command. A stopped definition is selected in source
automatically unless doing so would discard dirty edits.

At a visible breakpoint, watch stop, or manual instruction step, the source
workspace splits into source and a SEE pane for the current native definition.
They sit side by side when the source workspace is wide enough; compact windows
stack them inside that workspace, leaving the transcript and REPL available. The
SEE pane uses the same bounded native decoder and instruction text as terminal
`see`, caches the complete definition rather than its first sixteen instructions,
and highlights the saved RIP with an amber row and `>` marker. RIP denotes the
next instruction to execute. F10 follows it into callees and back into callers;
F5 restores the ordinary source viewport when execution resumes. Wheel scrolling
inside SEE reviews instructions; Shift-wheel reveals long operands horizontally.
The next step brings the current instruction back into view. Compact panes
collapse unused byte-column padding so mnemonics and call targets stay readable. Non-Firth addresses
are not dereferenced speculatively. Quiet timer-service frames do not open the
split until the pause becomes an interactive stop.

Source selection follows the executing code version even when a later definition
shadows its name. The source pane independently highlights the active source word with an amber
span and `>` gutter marker. For a direct native call or tail call, matching token
and instruction occurrence counts identifies the corresponding source call,
including repeated words while ignoring strings, comments, and common parsed
operands such as `[']`. Otherwise the definition name is highlighted. This is a
conservative source correlation, not a complete compiler instruction-to-token
map: inline primitives, macro expansion, and assembly bodies fall back to their
containing definition. Source bytes are validated against retained text before
using offsets in an edited document. Existing unsaved source is retained; edits
invalidate the highlight until the next stop/update, and navigation to another
buffer is avoided if that would discard changes. Execution highlights remain
separate from search/reference highlights and the editing cursor.

Use the SOURCE / GRAPH tabs or F4 to switch representations of a selected word
in the source workspace. `:graph name` opens an object; `:graph` toggles the
current definition. The transcript and REPL remain available. Graph mode is a
persistent, scrollable two-dimensional workspace of definition and allocation
objects. Newly opened objects are placed in free space around their origin;
existing objects retain their positions. Initial FIT shows the entire opened
graph. Click an overview object to center it in the viewport at readable size.

Words and named data allocations have a `[+] Docs` disclosure below their
titles when a contiguous comment block precedes their definition. Click it
to expand or collapse that documentation independently of the node's branch
control. Comment markers are stripped, long lines wrap, and the source or
memory rows move below the expanded block with their click targets. Docs start
collapsed; their state survives navigation, branch collapse, and graph refresh.
Historical definitions keep their own preceding comments.

Word objects contain their complete retained definition, including native
assembly definitions, preserving newlines and tabs and wrapping long physical
lines at sixty cells. Underlined source tokens are live navigation links:
click a word to open and connect its exact definition, or a data word to open
its named allocation. The destination node is centered horizontally and
vertically in the graph viewport. Following a link expands the destination's immediate
references without replacing the workspace. Blue arrows connect definitions;
green arrows connect data regions. Click an arrow to walk to its destination.
Recursive references are visible loops. Repeated references reuse an existing
object; data getters and interior pointers map to the containing allocation
rather than creating duplicate getter cards. Selecting an unrelated word from
`:graph name` does not invent a call edge.

Drag blank space or use the middle mouse button to pan in both dimensions.
Wheel pans vertically; Shift-wheel pans horizontally. Ctrl-wheel zooms around
the pointer. Arrow keys or h/j/k/l also pan; +/- zoom, f fits, b goes Back, and
0 centers the selection. The colon prompt remains available in canvas mode. Drag a node's title to move it freely while keeping its edges
attached; `[+]` expands its relationships and `[-]` collapses them. Collapse hides
nodes reached only through that branch, while shared nodes and independently
opened objects remain visible. Re-expansion restores the same nodes and positions,
and refresh preserves collapsed states. FIT or `:graph-fit`
shows all opened objects. BACK or `:graph-back` retraces selections without
removing objects. SOURCE or `:text` opens the selected object's source, including
the actual retained version of a shadowed definition. Right-click an object
also opens its source. REFRESH or `:graph-refresh` updates relationships and
metadata while preserving object positions and the camera.

Allocation objects show the region name, complete extent, numeric DATA address,
persistence, and a live sixteen-byte hex/ASCII view. Their `<` and `>` controls
page through the entire allocation. MEMORY opens the current page in the data
sidebar; WATCH toggles a watch over the named allocation. Click a pointer cell
to connect and explore its target as another allocation object. Pointer arrows
also inspect the first four complete cells of each allocation on expansion.
They are snapshots refreshed on request; computed addresses and other cells
are not inferred. Data-field recognition validates native create/value stubs
without executing them, including stubs with active breakpoint patches.

References include inline words and quoted execution tokens, excluding comments,
string contents, character operands, and local identifiers. They resolve to the
dictionary version visible at that retained source position, including recursive
and older shadowed definitions. Native literal data addresses are included;
words without retained source fall back to decoded native calls. The graph
represents compiled definitions, not unsaved edits or predicted dynamic calls.
The opened workspace is bounded at 512 objects, 2048 edges, and 8192 source
hyperlinks and reports truncation rather than overrunning its buffers.

Memory rows show a bounded allocation name plus decimal offset in the address
column, followed by the hexadecimal cell, volatility marker, and eight ASCII
bytes (a dot for each nonprintable byte). Long names are shortened in the row;
the selected-cell footer retains the full name, offset, extent, and numeric
DATA-relative address. Right-click a pointer cell or use PTR to follow it.

The editor maintains a separate data dictionary for `create`, `variable`, and
`value` allocations. Each record stores the named code entry, data-relative start,
byte extent, flags, and kind. It is sorted by data address, with independent name
lookup: a colon word shadowing a data name does not hide that allocation. Native
create/value stubs are validated without executing arbitrary words. The index
refreshes after new definitions, data growth, debugger dictionary rewind, or
volatile-registry changes; it is itself volatile and is reconstructed after save
or rebuild. Its flag bits are 1 for a declared extent and 2 for volatile overlap,
independent of the code dictionary's immediate flag.

Cells and literal allocation declarations such as `create shell-cmd 1024 allot`
have declared extents. For nonliteral layouts, the next distinct indexed data
start or current data frontier supplies an inferred span, displayed with `~`.
This is an inspection index rather than a replacement allocator: it does not
instrument every arbitrary allocator expression or map foreign heap allocations.
Known extents leave unnamed gaps unassigned rather than attributing all subsequent
memory to the nearest preceding name. Same-address aliases retain their names.

`:data shell-cmd` opens the allocation directly. `:watch shell-cmd` watches its
whole 1024-byte extent and opens it in memory; an optional length restricts the
watch to a prefix, and cannot extend beyond that indexed allocation.
`:unwatch shell-cmd` removes overlapping watches. Numeric offset/length and slot
commands remain supported. The sidebar watch list displays allocation names,
lengths, access counters, and enabled state.

The memory browser labels every displayed cell with its allocation name and
relative offset. `V` means all shown bytes are volatile, `v` means mixed volatility,
and `.` means saved data; the selected cell also shows one marker per byte below
its full allocation name and size. Common zero-extended cell values omit four
leading zero hex digits so region names fit in a compact sidebar; full 64-bit
values remain intact. All reads and pointer targets are bounded by allocated
Firth data. Click a row to select it. Its left gutter adds/toggles a cell watch,
and right-clicking the gutter clears that watch. PTR or the row's `>` follows a
native pointer; `<` returns to the prior viewport. Right-click a value in the row,
a register, or the data stack to inspect its data target. Click the allocation
label below the rows, or use `:data-source name`, to open its source declaration.
MODE cycles a watch through change/read/write/read-write, and GRAPH opens its
named owner's graph. Watch sidebar rows also toggle on left-click and clear on
right-click. Disabled watches retain their ranges, modes, and counters.

Use `{ ... }` to run Firth source asynchronously in a fork of the live image:

```forth
{ 1e dwell sf! s" haiku/salon" salon }
```

The child inherits the current dictionary, application data, working directory,
and data/float stacks. The block is compiled and executed only in the child;
its definitions and memory changes remain private. The parent immediately
receives the child PID on its data stack and stays available for editing and
REPL commands. In the RDNA salon, `dwell` names a single-precision data cell,
so `sf!` assigns it.
Braces can span input lines and appear inside definitions; strings, comments,
and `[char]`/`[']` operands do not terminate the block. An unmatched opening
brace continues collecting input until its closing brace arrives.

Child stdout and stderr, including native library output, stream into the
transcript. Start and exit/signal messages identify each child. `:jobs` lists
retained statuses, and `:stop PID` sends SIGTERM to a running child's process
group. The Firth equivalents are `jobs` and `PID job-stop`. Up to sixteen
children can run at once; completed slots are reused. Closing the editor kills
and reaps its remaining children. Children also terminate if their owning
process dies. Nested blocks forward their output through their owning child,
which waits for them before completing. This is process isolation for memory;
file writes and other external effects still affect the shared environment.

A child detaches the editor's reader, transcript hook, timer, and breakpoint
patches. Unknown words and uncaught exceptions fail that child without resetting
the parent's REPL; child `bye` exits the entire child process, including foreign
worker threads. A child can select a file with `run`; source EOF then finishes
that child instead of returning to inherited editor input. Child stdin starts
at `/dev/null`, so background commands cannot consume the parent's input.

Before forking, the editor unloads its GPU font texture and closes its window.
After fork the parent recreates its window, restores its size, position, and
maximization state, and uploads the retained CPU atlas. This can briefly recreate
the visible window; documents, history, debugger state, and all application stacks
stay live. Closing the connection before fork prevents the child from reusing
the editor's live graphics-driver queues and DRM resources. Copying raylib alone
is insufficient: a delayed hardware-window fork reproduced a stall in window
initialization and a parent radeonsi abort without any RDNA/HSA compute involved.

Graphical children receive a private raylib/GLFW instance, copied into a Linux
memory file and loaded with local binding preference. Existing raylib FFI caches
are recognized by their validated lazy-binding prologue and source metadata,
then rebound in the child. This permits a child to open and close its own window
without closing or using the parent's window. System graphics drivers remain
in the original loader namespace. Hardware presentation remains enabled by
default. For diagnosis, `1 ed-fork-software !` in the parent enables a child-only
`LIBGL_ALWAYS_SOFTWARE=1` override; `0 ed-fork-software !` restores the default.
The override affects presentation, not native RDNA/HSA computation, and leaves
the parent's environment unchanged. Other foreign resources, such as an already
initialized HSA queue or application-owned sockets, are inherited OS/library
state and may require application-specific reinitialization; fork does not
recreate them. GPU salon execution still requires its usual RDNA/HSA runtime.

Shell commands entered with `$ command` send both standard output and standard
error to the transcript and leave the shell wait status on the data stack, as
in the terminal REPL. Captured output also appears in transcript exports.

Use `:log-clear` or Ctrl-L to clear the displayed transcript. New output begins
in the cleared view; resizing and scrolling retain that boundary. Command IDs,
Up/Down recall, and replay remain available, and `:log-write path` still exports
the complete session archive, including output from before the display clear.

The watchpoint sidebar is a live monitor list, sampled on every GUI frame.
Each entry shows its current value: ranges up to one cell display a decimal
integer, and larger ranges show their byte count. Every entry also has an
up-to-eight-byte raw hex/ASCII preview, with an ellipsis for longer regions.
Values keep refreshing while entering commands, editing, or viewing other data,
including for disabled watches. Monitoring a variable such as `ed-frames`
therefore shows its changing contents directly in the watch list. Sampling the
view leaves detection snapshots, hit state, and traced read/write counts intact;
those counts describe monitored program accesses, not the inspector's reads.

WORDS or `:data-words [filter]` opens the named allocation browser, showing names,
start offsets, declared/inferred sizes, and volatile flags. Left-click an entry
to inspect its memory; right-click to open its declaration. The wheel scrolls the
filtered list, and MEMORY returns to cell view. Filtering does not replace source
search state.

`:volatile name` registers the allocation in the existing image volatile-range
mechanism and updates its data-entry flag. The immediate word `data-volatile`
marks the most recently declared data allocation, analogous to postfix `immediate`
for code: `create temporary-buffer 1024 allot data-volatile`. This annotation is
available in the editor image and its extensions; it does not make the getter's
execution token immediate. Saved data is zeroed consistently with ordinary
`address length volatile`, and native rebuilds recreate the annotation.

There are sixteen watches; each can span any bounded allocated Firth data range.
Snapshots up to 256 bytes remain inline; larger watches use heap snapshots that
are freed on removal. A stop opens memory at the accessed or first changed byte,
rather than only the start of a large allocation. Use
`address length ed-watch drop` from the REPL for an explicit range, and
`mode slot ed-watch-mode!` to select its access mode. `['] word watch-run` enables
software instruction tracing for that execution. Change mode stops after bytes
change. Read/write modes stop after a decoded instruction accesses the range,
including a write of identical bytes. Overlapping watches have independent read
and write counts; the memory browser shows their most recent instruction, symbol,
and accessed data offset. Counts accumulate until the watch is removed. Byte
string operations are tracked one actual iteration at a time. F5 resumes
monitoring; F10 steps once. `ed-watch-budget !` controls the instruction budget
between visible stops (default 100000). Monitoring is slower than ordinary
execution and is explicit: ordinary unmonitored code does not update counters.
Access tracking covers decoded explicit scalar/x87 memory operands and byte
string instructions in native Firth code; opaque foreign/kernel accesses,
implicit stack operands, and x87 environment save/restore operations are not
reported. It does not use hardware memory protection or infer accesses from
unchanged bytes. Change mode can still detect byte changes after such a call
returns to traced native code.

A guarded 100 ms SIGALRM service provides quiet inspection frames during native
application computation, including nonterminating user loops. Any key or click
can retain such a pause for REPL inspection; F5 resumes it. Idle editor frames
are not command history entries. The service avoids compiler/editor internals
and foreign code; time spent inside a blocking foreign call or a prebuilt library
loop can delay the window until application code is reached again. Its prior
signal disposition and interval timer are restored when the window closes.
The existing SIGTRAP machinery preserves the interrupted stacks, scratch,
parser/hooks, signal mask, and floating environment for both explicit and quiet
stops. Inspection uses separate stacks. As in the terminal debugger, definitions
compiled during a stop are temporary, while ordinary memory edits persist. General
fault recovery for SIGSEGV/SIGILL is still outside the runtime's contract.

The session retains every submitted Firth line, editor command, diagnostic, and
Firth text output without a fixed scrollback limit. Up/Down recalls editable REPL
commands; PgUp/PgDn scroll output. Replay creates new entries and stops at the
original requested endpoint. Replay-control entries are skipped to avoid chasing
new replay requests. Replay reexecutes commands against current state, including
file and other side effects; it does not rewind the native machine or undo those
effects. Editor undo affects document text only. History and transcript live in
memory until exported. The history export is Firth source; it requires the editor
image for recorded editor commands. Native C stdout/stderr bypasses the Firth text
sink. Session buffers, pointers, texture handles, timer installation, and hooks
are volatile; saved executables restart with terminal input and fresh UI state.

`cli-reader` is an optional native input xt. `cli-writer ( a n fd -- )` optionally
receives Firth stdout/stderr text; zero selects ordinary terminal behavior.
`debug-filter` returns zero for a normal stop, two for a quiet inspection entry,
or another nonzero value to single-step without showing the stopped CLI. The
raw signal entry records signal number, `si_code`, and breakpoint hits separately,
so quiet ticks cannot consume a real breakpoint. `editor-frame` optionally holds
an xt called after each rendered frame for extensions and deterministic UI tests.

The full image oracle builds the editor privately, runs document, layout, wrapping, source-navigation, and compilation checks in
`tests/editor.f` and
`tests/editor-io.f`, verifies new native words and unchanged side effects with
`tests/editor-auto.f`, checks unsaved live-definition navigation and error recovery
with `tests/editor-locate.f`, verifies clickable breakpoint, pointer, watch, and graph controls in
`tests/editor-debugger.f`, checks real stopped disassembly/source correlation,
repeated source words, dirty buffers, responsive split bounds, and preserved
stacks with `tests/editor-execution.f` in normal and shifted images, exercises
named data dictionaries, whole-buffer watches, volatile save sanitization, and
byte-identical data-entry rebuilds with `tests/editor-data.f` and
`tests/editor-data-image.f`, exercises real change/read/unchanged-write watchpoints,
step/breakpoint and timer stops, and
verifies live-image brace blocks, private child definitions/data, captured stdout/stderr,
multiline parsing, child failures, nested blocks, process cleanup, and preserved
integer/floating stacks and release/copy/restore ordering with `tests/editor-fork.f`, and
requires byte-identical normal and shifted-address rebuilds. These checks do not
require a display or font. The window is also exercised separately with real
compilation, breakpoint inspection, stepping/continuation, floating-stack
preservation, and recovery from an infinite native loop.
With a display and the system font available, run
`./firth-editor 's" tests/editor-fork-window.f" run'` to check delayed hardware
window forking, parent window restoration, private application data, retained
editor text, and all eight floating registers. This optional test closes its
windows automatically.

## Optional native compute and LLM serving

`make firth-rdna-compute` extends the GGUF/RDNA bridge with typed tensors,
quantized products, attention/KV, recurrent state, routing, MoE, LoRA and
prepared/static execution. Its reusable sources are under `rdna/`. It loads
no model and initializes no GPU during compilation.

`make firth-llm` adds the external serving checkout, selected by
`FIRTH_LLM_DIR` (default `$HOME/rdna/llm`). `FIRTH_LLM_IMAGE` selects the output
filename. `firth-llm.f` resolves this path at build time; canonical retained
source does not embed the checkout path. The external checkout owns tokenizer,
Llama/Mistral/Qwen graph policy, prefill, sessions, descriptor/socket transport,
control namespace and FUSE host code. Its README documents ordinary Firth
frontend words and the reusable library contracts. These targets are optional
and do not add an external checkout requirement to `make all`.

Native compatibility reserves byte/float literal storage before writing it,
so `allot` does not erase initialized literals during a source rebuild.
`name>xt` consumes both source operands on success and failure. Deferred policy
registration has 128 slots. `catch` retains the complete x87 state per frame
and restores it on `throw`, while successful calls retain their floating
results. Nested ordered GPU scopes retain their ownership on the return stack.
ROCr queues, handles and allocation registries are volatile, as are the new
compute/model/transport ownership tables; saved images reopen fresh resources.

`tests/image.f` includes native compute generation and compatibility checks
without a GPU or the external LLM checkout. The external Forth test runner
exercises CPU controls/transport, GPU numerical references and optional local
Llama model tests, including saving and reopening a loaded model. Full LLM
images also pass byte-identical rebuild and shifted-mapping checks.

The optional combined image includes the editor, graphics infrastructure and all
LLM sources in one navigable runtime:

```sh
make firth-editor-llm
./firth-editor-llm editor
```

Its REPL supports `llama3.2 s" Hello!" chat type cr`, with
`mistral7b` and `qwen38` selecting the other supported model profiles.
Selection is lazy: the first `chat` opens the selected checkpoint; later turns
retain its conversation. `chat-reset` starts a new conversation and
`chat-close` releases owned resources. The returned string is borrowed until
the next chat/reset/close. The LLM README documents checkpoint paths, settings,
explicit session binding and completion reasons. Model code and data are
available to the existing source browser, graph and watches; this target adds
no specialized LLM visualization. No GPU or model is opened when building or
starting the image. Its `bye` closes the editor and exits the entire process,
including native library worker threads.

`make editor-llm-test` checks retained LLM source, graph/data navigation,
model selectors and API availability without opening a window or GPU. On a
host with a working display and local Llama checkpoint,
`./firth-editor-llm 's" tests/editor-llm-window.f" run'` opens a window,
queues a real chat through the REPL, checks its reply and closes automatically.
The image oracle also tests worker-safe exit using a native thread fixture.

The combined editor wraps `chat` with a temporary safe-boundary service. It
refreshes the workspace and token progress at most about 30 times per second;
Escape, F6 or a window-close request cancels generation at the next service
boundary. It does not execute other REPL/editor commands inside inference. The
user `chat-service` callback is chained and restored on success or exceptions,
and the entire x87 stack is preserved around drawing. Timer-driven inspection
is suspended during this explicit service and its prior flag is restored.
Initial model loading remains synchronous and displays a preparation status;
window service begins when the session reaches its first inference boundary.
After cancellation, use `chat-reset` before another turn. The reply still
returns as a borrowed string and prints only when the caller uses `type`.
`tests/editor-chat.f` checks refresh, cancellation, callback/timer cleanup and
all eight floating registers using deterministic window/session fixtures in
the full image oracle.
