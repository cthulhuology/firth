## Current bootstrap execution model

This section takes precedence over older state and layout descriptions below.

SwiftForth runs `bootstrap.f`, which owns the host cursor storage and lookup
adaptation and executes the unified `asm.f` to assemble the bootstrap kernel.
`asm.f` includes the sized integer moves and scalar SSE instructions.
The bootstrap can be loaded as a library for direct inspection by the oracle.
`ansi.f` holds the host compatibility adapters and preserves native ANSI control
words for the oracle. `bootstrap-output` selects the output executable path.
`sf build.f` uses the shared host library `seed.f` to assemble a temporary seed.
That seed compiles the compiler and `cli.f` into the executable `./firth`.
The build runs the resulting compiler's self-check before saving it.
Standalone `bootstrap.f` remains an arithmetic startup smoke, rather than the
normal build entry point.

```
sf build.f
./firth                             # read stdin, prompting on a terminal
./firth 20 22 + . cr                 # execute words, then continue with stdin
./firth 20 22 + . cr bye             # execute words and exit
./firth words bye
./firth 's" example.f" run'          # select file input, then resume stdin
./firth 's" firth.next" rebuild'      # rebuild embedded sources and exit
```

CLI arguments are Firth source, separated by spaces; they are not option flags.
Quote source where the shell would otherwise expand it. `help`, `words`, `run`,
`rebuild`, `selftest`, and `bye` are ordinary dictionary words. `run` selects a
file as the next input stream after the current fragment executes. `bye` and
successful rebuilds exit zero; invalid input exits nonzero. Input lines are
limited to 256 bytes, and definitions may span lines. Source text persists so
later lines can use earlier definitions and strings. EOF exits cleanly and
rejects an unfinished colon definition.

Firth compiles each input buffer into scratch. Ordinary words compile calls;
immediate words run their compilation behavior. At the end of the buffer,
Firth appends a return, restores the permanent cursor, and executes scratch.
Assembler words called by that fragment emit permanent code through the same
cursor used by the native compiler. The host supplies stored `'c` / `'code`
values; the target supplies cursor accessors with the same spelling.

Definition boundaries also finish pending fragments when their results are
needed. `def` records an immediately visible entry and collects assembler calls
in scratch. The next definition, `immediate`, or input boundary executes the
assembler fragment and finishes the body. `:` compiles a callable body into
permanent code; `;` appends a return and resumes scratch. Constants and values finish
their operand fragment before emitting their bodies. These are compiler
operations, not conventional Forth STATE transitions. `[` and `]` remain explicit
scratch helpers; definition words use the underlying operations directly.

Dictionary execution tokens are signed offsets from the code base; negative
means immediate. Dictionary names use offsets from the persistent source base,
including when a later input buffer starts partway through that source.
Definitions are visible before their bodies exist, allowing recursive compilation.
Calling an unfinished body is the programmer’s responsibility. Compiler words
that replace themselves use explicit, stable implementation names.
Replacement dispatch hooks are staged in six cells at header offsets 320–360
and installed only after the input fragment completes. `offset` / `offset6` / `offset7`
parse names while compiling and calculate their displacements when scratch assembles the corresponding code.

Control words share one convention in the host assembler, target assembler,
and kernel: forward and backward references are absolute code addresses on the
data stack. `mark` produces a reference and `resolve` consumes one. `case` uses
a zero sentinel below its pending exit references. Compile-time references never
sit between machine return addresses; counted-loop indices and limits still use
the return stack in the generated runtime code. Bootstrap host adapters invoke
the shared assembler words rather than keeping a separate reference stack.

Run `sf tests/image.f` from this repository. The SwiftForth oracle uses
`/usr/local/bin/sf`, builds in a temporary directory, and executes the actual
x86-64 target evaluator. Besides focused compiler regressions, it compiles
`asm.f`, `const.f`, `core.f`, and `alu.f`, executes a generated primitive, switches
to the rebuilt dispatch, and recompiles the assembler, constants, and kernel
in a subsequent buffer. It also compares serialized images byte for byte and
checks both build entry points. Existing executables, untracked files, and
editor swap files are left alone. Run `sf tests/elf.f` for just the six ELF
smokes: both static build entry points, their ELF layouts, the dynamic ELF
layout, and the libc/dlopen/dlsym path. The dynamic smoke builds its tiny C
fixture in the same private temporary directory. The CLI reader appends stdin
and file input to the persistent source segment. The oracle also checks CLI
evaluation, stdin continuation, multi-line recursion, retained stack contents
and strings, signed decimal output, file input, help, dictionary listing, and
input failures.

`sf tests/abc.f` runs the self-compilation verification alone; the full oracle
also includes it. SwiftForth seeds A with the compiler sources. A compiles and
writes B, then B compiles and writes C. `image.f` performs both builds and ELF
serialization inside Firth using Linux syscalls. The oracle validates the ELF
layouts, requires complete byte-for-byte equality of B and C, and executes both
images' checks for strings, literals, recursion, arithmetic, and loops.

Each rebuild emits a fresh code and dictionary region. Compilation order
resolves code references to definitions in that build; no instruction decoder
or code relocation pass is used. `org,` emits RIP-relative address calculation
using its offset within the output image, so startup discovers the code base
wherever ELF loads it. `[']` captures code references relative to RIP; string
addresses use offsets from that runtime code base.
Saved headers contain fresh process state, and the source package persists in
the image so it can rebuild again. This path saves the compiler with zeroed
data storage; arbitrary initialized application data is not a general image
snapshot yet. The oracle also loads B at another address and requires its
rebuilt output to match C exactly. See [tests/README.md](tests/README.md) for the
test entry points.


## System Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                        forth (ELF executable)                       │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  12 KB ELF wrapper  (pages 0-2)                              │   │
│  │  ┌─────────────┐  ┌────────────────┐  ┌──────────────────┐   │   │
│  │  │  ELF header │  │ startup        │  │ dynamic linker   │   │   │
│  │  │  + phdrs    │  │ trampoline     │  │ metadata         │   │   │
│  │  └─────────────┘  └────────────────┘  └──────────────────┘   │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Canonical image  (page 3 onwards, ~640 KB)                  │   │
│  │  ┌──────────┐  ┌────────────┐  ┌────────────┐  ┌─────────┐   │   │
│  │  │  header  │  │    code    │  │ dictionary │  │ source  │   │   │
│  │  │  64B     │  │  ~2048KB   │  │  ~1024KB   │  │ ~2048KB │   │   │
│  │  └──────────┘  └────────────┘  └────────────┘  └─────────┘   │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Source Organization

```
core.f  -- forth kernel ( to be compiled first, self-hosting )
alu.f   -- forth VM functions (+ - * / mod and or xor not neg swap ...)
asm.f   -- forth x86_64 assembler (requires only 29 words)


```
### Register Allocations

rax - tos, syscall 
rbx - org, reserved         <-- set via org, during startup
rcx - count, 
rdx - tmp, sys_arg3
rsp - return stack pointer  <-- processor native return stack
rbp - data stack pointer    <-- [rbp-8] is next on stack, rbp points at free data stack
rsi - src, sys_arg2
rdi - dst, sys_arg1
r8  - scratch, sys_arg5
r9  - scratch, sys_arg6
r10 - scratch, sys_arg4
r11 - scratch
r12 - 'code, reserved       <-- initial value from 'CODE #CODE +
r13 - 'data, reserved       <-- initial value from 'DATA #DATA +
r14 - 'dict, reserved       <-- initial value from 'DICT #DICT +
r15 - 'source, reserved     <-- initial value from 'SOURCE #SOURCE +


### Memory Layout

```
Byte offset   Size Bytes  Pages       Content
───────────   ──────────  ─────────   ──────────────────────────────────────────────
0             64          0           Image header (see below)
64            4032        0           Header padding (zeroed) → page boundary at 4096
4096          2048000     1-500       Code section  (x86-64 machine code) 500 pages
2052096       1024000     501-750     Dictionary section
3076096       2048000     751-1250    Source section (verbatim forth.f text)
5124096       4096        1251        Stack guard
5128192       8192        1252-1253   Data stack
5136384       4096        1254        Stack guard
5140480       8192        1255-1256   Return stack
5148672       4096        1257        Stack guard
5152768       8192        1258-1259   Signal stack
5160960       2048000     1260+       Data section
```

Page 0 (0–4095) holds the header; the code starts on page 1.
Page 0 address is stored in rbx, and is copied to page 751
which is the start of the data segment on boot.

```
Field               Value / Meaning         Offset
────────── ───────────────────────────────  ──────  
LIBDL      libdl pointer                    +0
ARGC       command line arugment count      +8
ARGV       command line argument vector     +16
#DS        size of data stack               +24
SP0        data stack back pointer          +32
#RS        size of return stack             +40
RP0        resturn stack base poitner       +48
#CODE      size of code segment             +56
'CODE      code segment pointer             +64
>CODE      code segment offset              +72
#DATA      size of data segment             +80
'DATA      data segment poitner             +88
>DATA      data segement offset             +96
#DICT      size of dictionary               +104
'DICT      dictionary segment pointer       +112
>DICT      dictionary offset                +120
#SOURCE    source segment size              +128
'SOURCE    source segment pointer           +136
>SOURCE    source offset                    +144
>LAST      compiling word offest            +152
#TIB       length of input buffer           +160
'TIB       address of input buffer          +168
>IN        offset in input buffer           +176
#IN        length of parsed word            +184
IN>        offset of parsed word            +192
#LINE      line number                      +200
'LINE      address of line                  +208
#SCRATCH   size of scratch buffer           +216
'SCRATCH   address of scratch buffer        +224
>SCRATCH   scratch segment offset           +232
'MAIN      xt to execute on startup         +240
>ACCEPT    xt to accept input               +248
>LOOKUP    xt to find a word                +256
>NUMBER    xt to conver a word to literal   +264
>COMPILE,  xt to compile an xt              +272
>EXECUTE,  xt to comile a scratch call      +280
>ERROR     xt to compile quit on error      +288
```

### Dictionary

```
The dictionary consists of 3 cells:

+------------------------------------------------------+
| 0  |   4 | offset of word quit in source 'SOURCE 4 + |   <--- 'DICT
| xt | len | offset of word in source                  |
| ...                                                  |
| xt | len | offset oflast word defined in source      |   <--- >LAST
| ... free dictionary                                  |   <--- r14   == 'DICT #DICT +
|                                                      |   <--- 
+------------------------------------------------------+   <--- 'SOURCE
```

Fields:
xt     - offset to word relative to 'CODE
-xt    - immediate word, negate to get offest from 'CODE 
len    - length of the word in source
offset - offset in 'SOURCE to word

def ( "word" -- )  creates a dictionary entry like FORTH CREATE
but doesn't do anything other than:

def def
    parse call,             \ call parse
    [r14] r12 mov,          \ save xt in dict
    rcx #IN [r13] mov,      \ load #IN
    8 [r14] rcx mov,        \ save #IN in dict
    rdx IN> [r13] mov,      \ load IN>
    16 [r14] rdx mov,       \ save IN> in dict
    >LAST [r13] r14 mov,    \ update >LAST to point at new entry
    r14 24 add,             \ advance r14 past end
    ret 
end


The entry point for the elf is a routine at the start of the code segment
which looks up the value of the xt in 'MAIN in the header and then jumps to 
the code segment relative xt address. The header value 'MAIN is modifable by 
a word called 'program:'

program: word

which consumes the next work in the input and generates a new copy of the elf
with the current dictionary and code segment (and initialized data segment,
and sets the header value of 'MAIN in the new image to the xt associated with
that word and names the resulting binary the same word, setting it mode 0755


Stateless Compiler && JIT interpreter
-------------------------------------

Unlike traditional Forths, this system uses a scratch compilation technique for
immediate words.  The word [ is an immedate word that redirects the code compilation
pointer >CODE to a scratch region, (preserving the 'CODE offset in >SCRATCH for 
future recovery) and returns to the main >ACCEPT input loop.  Compiling words then compile
to the 'SCRATCH segment via the >CODE pointer as they normally wold and the routine
pointed to by >COMPILE, writes to the 'SCRATCH + >CODE address.  Immediate words 
encountered during this process are executed via a 'CODE + -xt jump, where as normal
words are simply compiled via >COMPILE, as a call to the 'CODE + xt address.

Whe the word ] is encountered, the value of >SCRATCH is restored to >CODE and >SCRATCH
is zeroed, a final return instruction is compiled and the ] jumps to 'SCRATCH.  The
compiled code in 'STRATCH is then executed.  This dual compilation strategy means that
a lot of STATE aware words in traditional forths only have a single behavoir but
by the same tokens, many words that only work in a colon definition context work 
naturally in both contexts. 
