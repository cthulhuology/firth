# The kernel

`core.f` is the machine. `asm.f` is the assembler that machine is written in. `FIRTH.md` is the layout of the image and the rule for `[` and `]`. Words are verbs and there are no nouns. A name is an xt, and the xt is code that runs. The bytes at that xt are the source of truth. The system reads them at runtime, and it will rewrite them in place. Bodies that are empty in `core.f` are filled in below from the way the loop already calls them. A word that parses a name runs while that name is still the next input. A word that only transforms `rax` runs as one of the five steps in `eval`.

The source is postfix assembler. `dst src mov,` reads as `mov dst, src`. A memory source loads, a memory destination stores, because `mov,` selects opcode `$8b` or `$89` from the source operand. `reg imm #mov,`, `#add,`, and `#cmp,` are the immediate forms. `reg reg add,`, `cmp,`, and `xor,` are the register forms. `disp [reg]` is a memory operand. `call,` is a register call. `#call,` is `E8 rel32`. `ret,` is `C3`. `org,` is `lea rbx, [rip-7]`, so `rbx` becomes the address of that instruction. `offset name` is an immediate word in `asm.f`: it ticks `name` and leaves a displacement for a following `#call,`, `#jmp,`, or conditional branch. Those branches only reach a word that already has a `def`. `asm.f` spells the equal/zero branch `#jz,`. `quit` spells the same opcode `#je,`.

## Registers and the stack

| register | role |
| --- | --- |
| `rax` | top of the data stack, and the value returned by a syscall |
| `rbx` | org, set by `org,`. An xt is a byte offset from here |
| `rcx` | scratch count |
| `rdx` | scratch, and the third syscall argument |
| `rsp` | machine stack. Calls, returns, and the Forth return stack are this pointer |
| `rbp` | data stack. It points at the first free cell. The stack grows up |
| `r12` | emission cursor, absolute |
| `r13` | header base, absolute. Every header cell is `disp [r13]` |
| `r14` | dictionary cursor, the first free entry |
| `r15` | source cursor, loaded by `start` and left for the source segment |

Push is the pair `,code` already uses in reverse and `lit,` names in its comment:

```
0 [rbp] rax mov,    \ mov [rbp], rax
rbp 8 #add,         \ add rbp, 8
```

Drop is the pair `,code` emits after its store:

```
rax -8 [rbp] mov,   \ mov rax, [rbp-8]
rbp -8 #add,        \ add rbp, -8
```

`[rbp-8]` is the second stack cell. `rbx` and `r13` stay put across ordinary words. `r12` moves when something emits or when `[` or `]` runs. `r14` moves only when a dictionary entry is created.

## Image

The file is one image. Page 0 holds a 64-byte header and padding out to 4096. Code starts at 4096. `org,` sits at the start of that code, so `rbx` is the code base and an xt is a code offset. Callers turn an xt into an address with `rdx rbx add,` and `rdx call,`. A stored xt of 0 means the search failed, so the word whose first byte is `rbx` cannot be looked up. That word is `start`.

| offset | bytes | contents |
| --- | --- | --- |
| 0 | 64 | image header |
| 64 | 4032 | pad to the next page |
| 4096 | 2048000 | code |
| 2052096 | 1024000 | dictionary |
| 3076096 | 2048000 | source text |
| 5124096 | 4096 | guard |
| 5128192 | 8192 | data stack |
| 5136384 | 4096 | guard |
| 5140480 | 8192 | return stack |
| 5148672 | 4096 | guard |
| 5152768 | 8192 | signal stack |
| 5160960 | 2048000 | data |

`FIRTH.md` copies the page-0 header onto the data segment at boot. `r13` points at that copy. `start` loads it with `r13 'HEADER #mov,`. Header stores (`#TIB`, `>LAST`, the hook xts) write the copy.

`RS0` and `DS0` in `core.f` are the return-stack and data-stack bases. `FIRTH.md` spells those cells `RP0` and `SP0`. `quit` reloads `rsp` and `rbp` from them.

## Header

Offsets are the ones in `FIRTH.md`. The scanner and the hooks use these cells:

| offset | cell | what it holds |
| --- | --- | --- |
| 32 | `SP0` / `DS0` | initial `rbp` |
| 48 | `RP0` / `RS0` | initial `rsp` |
| 64 | `'CODE` | code pointer. `start` loads `r12` from it |
| 72 | `>CODE` | code offset, saved while the cursor is in scratch |
| 88 | `'DATA` | data pointer |
| 96 | `>DATA` | first free data offset |
| 112 | `'DICT` | dictionary base. Search stops here |
| 136 | `'SOURCE` | source base. Names are read from here |
| 152 | `>LAST` | address of the newest dictionary entry |
| 160 | `#TIB` | byte length of the current input |
| 168 | `'TIB` | address of the current input |
| 176 | `>IN` | next input offset |
| 184 | `#IN` | length of the token just parsed |
| 192 | `IN>` | start offset of that token |
| 216 | `#SCRATCH` | size of the scratch page |
| 224 | `'SCRATCH` | address of the scratch page |
| 232 | `>SCRATCH` | saved code offset while emission goes to scratch |
| 240 | `'MAIN` | org-relative xt `start` calls |
| 248 | `>ACCEPT` | org-relative xt of the reader |
| 256 | `>LOOKUP` | org-relative xt of the search |
| 264 | `>NUMBER` | org-relative xt of the literal step. `core.f` writes `>NUMBER,` |
| 272 | `>COMPILE,` | org-relative xt of the call step |
| 280 | `>EXECUTE,` | org-relative xt of the immediate step. `core.f` writes `>EXECUTE` |
| 288 | `>ERROR` | org-relative xt of the failure step |

`|TIB|` is the maximum read, the size `accept` passes to the read. The scratch page is executable and writable. `]` calls it.

## How a definition is laid down

`def` writes a dictionary entry and emits nothing. The lines after it are executed, and the assembler words among them append bytes at `r12`. `def` inside `quit` plants the entry for `refill` at that point in the stream and then falls through. The same is true of `eval`. Nothing is planted between `start`'s `rdx call,` and `exit`, so a return from `'MAIN` continues at `exit`.

While this file itself is being assembled, `r12` stays on the code cursor and each mnemonic runs immediately. The empty words are what the running image needs once those same mnemonics are ordinary dictionary words. An ordinary word is compiled as a call. The call runs later, when the scratch fragment or the colon body runs.

## start and exit

```
org,
r13 'HEADER #mov,
rsp RS0 [r13] mov,       \ rsp = return-stack base
rbp DS0 [r13] mov,       \ rbp = data-stack base
r12 'CODE [r13] mov,     \ emission cursor
r14 'DICT [r13] mov,     \ dictionary cursor
r15 'SOURCE [r13] mov,
rdx 'MAIN [r13] mov,
rdx rbx add,
rdx call,                \ call the org-relative xt in 'MAIN
```

`exit ( n -- )` ends the process. `rax` is the status. `accept` returns a negative count on a failed read, and `refill` branches to `exit` on that flag.

`program: name` is the architecture's way to set `'MAIN`. It takes the next word, writes a new image with the current code, dictionary, and initialized data, stores that word's xt in the new image's `'MAIN`, names the file with the word, and marks it executable.

## quit, accept, and the line

`quit` reloads `rsp` and `rbp`, then falls into `refill`.

`accept ( -- n )` zeros `rdx` and stores it to `#IN`, `>IN`, and `IN>`. It reads at most `|TIB|` bytes into `'TIB`, stores the count in `#TIB`, and leaves that count in `rax`.

`refill` loads `>ACCEPT`, adds `rbx`, and calls it. A zero count branches to `quit`. A negative count branches to `exit`. A positive count falls into `eval`.

`eval` runs the five hook words, in order, every token. It then compares `>IN` with `#TIB`. The less-than branch returns to `eval`. Otherwise it jumps to `refill`.

That jump is the end of a line. If `r12` is inside the scratch page, the line is interpreted: do what `]` does, then what `[` does, then refill. The fragment runs with the code cursor selected, and the next line is gathered in scratch again. If `r12` is outside scratch, a colon body is still open and the next line continues it. `quit` selects scratch after reloading the stacks, so the first line is gathered there.

`core.f` currently jumps straight to `refill`. The scratch rule is what makes a multi-line body such as `accept` append machine code. The definitions in this file contain no `]`. The end of the buffer is where an open fragment runs.

## One token

Each hook is an org-relative xt in the header. `eval` loads it, adds `rbx`, and calls it. The five share `rax`, and `rax` is the top of the data stack, so they have a stack protocol.

`lookup` pushes the old top and leaves an xt, or 0. `execute`, `compile,`, and `number,` replace `rax`. `error` drops one cell when `rax` is not positive. A token that finds a word, plants a call, or plants a literal therefore has a net stack effect of zero, plus whatever an immediate word did to the real stack.

| step | when it acts | `rax` on the way out |
| --- | --- | --- |
| `lookup` | always. Parses the next name and searches | xt, or 0 |
| `execute` | xt negative | `-1` after the immediate word returns |
| `compile,` | xt positive | `-1` after the call is planted |
| `number,` | xt is 0 | `-1` if a literal was planted, `0` if the token is empty, `1` if it is not a number |
| `error` | `rax` positive | transfers to `quit` |

`-1` skips the later tests. `compile,` acts on `rax > 0`, `number,` acts on `rax = 0`, and `error` acts on `rax > 0`. An empty token leaves 0, `error` drops it, and the `>IN` test ends the line once parse has consumed the remainder.

The immediate step runs the word with the xt removed, so the word sees the caller's stack. After the word returns, the step pushes `-1`. `error` drops that `-1` and the word's own top is visible again.

```
\ execute, when rax is negative
r10 rax mov,
r10 neg,
rax -8 [rbp] mov,
rbp -8 #add,
rdx r10 mov,
rdx rbx add,
rdx call,
0 [rbp] rax mov,
rbp 8 #add,
rax -1 #mov,
```

A non-negative xt is left alone for `compile,`.

## parse and lookup

`parse ( "name" -- )` walks `'TIB`. The comment above it is the whole rule. From `>IN`, skip bytes up to 32. `IN>` becomes the start of the token, `#IN` its length, and `>IN` the first byte after it. A remainder that holds nothing leaves `#IN` at 0 and `>IN` at `#TIB`, so the line test fails and `eval` refills. `parse` leaves the data stack alone. `def` calls it with `offset parse #call,` while `rax` may be live, and `lookup` calls it after pushing the old top.

`lookup ( -- xt )` pushes, calls `parse`, and searches. The search walks entries from the address in `>LAST` down by 24 until the address is below `'DICT`. The cell at entry+8 is the length. The cell at entry+16 is an offset from `'SOURCE`. The token occupies `#IN` bytes at `'TIB + IN>`. Equal length and equal bytes select the entry. The cell at entry+0 is returned with its sign intact. No match leaves 0. Newest entry wins.

Names in the dictionary are source bytes. `IN>` is an offset in the input. Those name the same bytes when the input being compiled is the source segment, which is the case `FIRTH.md` describes: the stored offset is an offset from `'SOURCE`.

The assembler word `'` parses one name and leaves its xt. `offset` and `patch` call it while they are already running, so the name they tick is still sitting in the input. A missing name takes the error path.

## compile, and number,

`compile, ( xt -- )` runs when `rax > 0`. It plants a relative call at the emission cursor, the same `E8 rel32` as `#call,`. The target is `rbx + rax`. The displacement is `target - (r12 + 5)`. It advances `r12` by 5 and leaves `-1`. A non-positive `rax` is left unchanged.

`number,` runs when `rax` is 0. An empty token (`#IN` is 0) leaves 0. Otherwise the bytes at `'TIB + IN>` are a literal, in the forms `asm.f` writes:

- a run of decimal digits
- a leading `-` and then decimal digits
- a leading `$` and then hex digits, `0-9` `a-f` `A-F`

Success appends a literal at the emission cursor and leaves `-1`. Failure leaves `1`.

The literal `lit, ( n -- )` appends is the sequence its comment names. Push, then load `n` into `rax`:

```
0 [rbp] rax mov,
rbp 8 #add,
rax n #mov,
```

`lit,` then drops `n`. The body in `core.f` is that shape written as `lit,`'s own instructions, including `rax swap #mov,`. Callers (`number,`, `constant`) need the sequence appended at `r12` and `n` consumed.

## error

`error` drops `rax` when `rax` is not positive. The drop restores the top that `lookup` pushed.

A positive `rax` is an unknown token, the `#IN` bytes at `'TIB + IN>`. `error` transfers to `quit`. `quit` reloads the stacks and reads another line. The header gloss for `>ERROR` is that this step quits on error.

That path reloads `rsp` and `rbp`. It does not repair a header the failing code already overwrote. The repair is a shadow of the header block: the same offsets at a second base, restored on `error` and on a caught signal, then `quit`. `error.md` is that design. The shadow is not a read or write barrier.

## Dictionary

An entry is three cells, 24 bytes, and nothing else.

| offset | contents |
| --- | --- |
| 0 | xt, org-relative. Negative means immediate |
| 8 | name length, `#IN` at the time of the definition |
| 16 | name offset, `IN>` at the time of the definition |

`>LAST` holds the address of the newest entry. `r14` is the next free address. `def` does only this:

```
offset parse #call,
0 [r14] r12 mov,         \ xt is the emission cursor
rcx #IN [r13] mov,
8 [r14] rcx mov,
rdx IN> [r13] mov,
16 [r14] rdx mov,
>LAST [r13] r14 mov,
r14 24 #add,
```

The entry is the xt of a verb, the length of its name, and the source offset of that name. The name does not denote a cell, a number, or an address.

`def` parses, so it runs during the scan, while the name is the next input. The xt it stores is `r12`. Recording a code word therefore happens with `r12` on the code cursor. In the scanner that means the `]` action first (run whatever the line has already gathered, and aim `r12` at code), then the store above, then the `[` action, so the following lines are gathered in scratch and executed at the end of each line. Those lines are the body. They emit at the code cursor `def` just recorded. `def` leaves the mode to `[` and `]`. It emits no bytes of its own.

`immediate ( -- )` marks that entry. The flag is the sign of the xt, which is what `execute` tests and what `FIRTH.md` defines. Negate the cell at `[>LAST]`:

```
rdx >LAST [r13] mov,     \ address of the newest entry
rcx 0 [rdx] mov,
rcx neg,
0 [rdx] rcx mov,
```

The instructions in `core.f` for `immediate` negate the `>LAST` cell itself and store that pointer back. The sign of the xt is the flag.

Words that parse a name or move the cursor are marked this way, so `execute` runs them before the next token. That set is `def`, `:HEADER`, `immediate`, `constant`, `value`, `to`, `[`, `]`, `:`, and `;`. `immediate` is marked by storing its own xt negative. After that, the word `immediate` marks the others.

## The bytes

The dictionary records where a verb's code is. It does not record a second copy of what that code means. Anything that needs the offset of a `value`, the literal inside a `constant`, or the target of a call reads the bytes at `rbx` plus the xt and trusts them. `to` does this when it lifts `off` out of the fetch. A later rewrite of those bytes is the new truth. The reader sees the rewrite.

Peephole edits are part of that. A tail call is one. `compile,` plants `E8 rel32`. When that call is the last action of a verb, `;` would next plant `ret` (`C3`). The call opcode becomes `E9`, a `jmp` with the same displacement, and the `ret` is not planted. The callee returns straight to the caller's caller. The same pass can fold other local instruction patterns. The edited bytes are what lookup's xt points at, and what the next reader decodes.

## The emission cursor

`r12` is the only cursor the kernel writes through. `compile,`, `lit,`, `,code`, and the assembler all append there.

The assembler sees the same address as a base and an offset. In `asm.f` those are the verbs `'code` and `'c`, and `,c` stores a byte at the address `'code` leaves plus the offset `'c` leaves, then advances `'c` with `to`. In the header the same pair is `'CODE` and `>CODE` while code is selected, and `'SCRATCH` and a scratch offset while a line is being gathered. The invariant is `r12 = base + offset`. `[` and `]` move the base, the offset, and `r12` together by running those verbs and `to`.

`[`, immediate, aims emission at scratch and returns to `eval`. If `r12` is already inside the scratch page, the code cursor is already saved and `[` leaves that save alone. Otherwise it stores the code position in `>SCRATCH` and points `r12` at `'SCRATCH`. The following tokens are ordinary calls and literals compiled into the scratch page. Immediate words still run at once.

`]`, immediate, closes that fragment. `FIRTH.md`: restore the saved code offset into `>CODE`, clear the saved offset, plant a `ret` at the end of the fragment, and call `'SCRATCH`. The call happens after `r12` is the code cursor, so a mnemonic that runs inside the fragment appends to code. Emitters advance `r12`, and that advanced address is the code cursor after the return. An empty fragment (`r12` still equal to `'SCRATCH`) restores the code cursor and does not call.

Inside a colon body `r12` is already on code, so `]` has no fragment to run and returns. `[` from inside a colon body saves the middle of the definition and gathers the following tokens in scratch. The matching `]` runs them with `r12` back in the middle of the definition. That is why a word written for a colon body also runs on an open line. The line is a colon body that lives for one `]`.

`,code ( n -- )` stores `rax` at `[r12]`, adds 8 to `r12`, and drops. It appends a raw cell into the code stream.

## :HEADER

`:HEADER ( n -- )` publishes the code cursor into a header hook. The source uses it as `>ACCEPT :HEADER` immediately before `def accept`, and the same way for `>LOOKUP`, `>EXECUTE`, `>COMPILE,`, `>NUMBER,`, and `>ERROR`.

`n` is the field offset. The word is immediate, and the offset is produced by the tokens in front of it, so it runs the `]` action first. `rax` is then the offset, and `r12` is the code cursor. It stores `r12 - rbx` at `[r13 + rax]`, drops, and runs the `[` action so the following `def` line is interpreted. The stored number is the same kind of xt `eval` adds to `rbx`.

The body in the file stores `r12` at `[r13]` and returns. The call sites are the spec: the destination is `r13 + n`, and the value is the org-relative cursor of the word that follows.

## Data

`'DATA` is static storage inside verbs, and `r13` is its base for the whole run. The header is the prefix. Each field is a fixed displacement from `r13`, written into the verb that uses it when that verb is built. `>DATA` is the frontier after that prefix. A verb that allocates reads the frontier and adds the size to `>DATA`. The displacement is then part of that verb's code. The segment does not move while a verb runs.

Running the verb is the access. `quit` contains the displacement of `RS0`. `eval` contains the displacement of `>LOOKUP`. `def` contains the displacement of `>LAST`. A `value` contains the displacement allotted for it, and the instruction is a move through `[r13+off]`. The header, the hook xts, the input cursors, and every allocation past `>DATA` are this and nothing else.

`,data ( n -- )` writes `n` at the frontier and advances `>DATA` by 8. The instructions in `core.f` store at `[r13]` and add 8 to `r13`. The base stays on the header. The frontier is `>DATA`. Storage whose displacement sits in no verb has no name, because a name is a verb and the access is the execution of one.

## constant, value, and to

All three are immediate. `constant` and `value` need the value now, so each starts with the `]` action. The fragment in front of them runs, `rax` is `n`, and `r12` is the code cursor. They record a dictionary entry there, plant a body, and run the `[` action.

`constant ( n "name" -- )` builds a verb that pushes `n`. The body is `lit,` of `n` followed by `ret,`. The number is an immediate in that verb. `constant` allocates nothing in `'DATA`. `n` is held aside across `parse`, because `parse` uses the scratch registers.

`value ( n "name" -- )` builds a verb whose code contains one static offset into `'DATA`. `off` is the current `>DATA`, the cell allotted for this verb. Store `n` at `[r13 + off]`, then add 8 to `>DATA`. The body pushes, then loads that cell, then returns:

```
0 [rbp] rax mov,
rbp 8 #add,
rax off [r13] mov,      \ mov rax, [r13+off]
ret,
```

Running the verb fetches the cell. The offset stays in the instruction. Lookup returns the xt of this code in the code segment.

`to ( n "name" -- )` is the meta-compilation word that modifies a `value`. It parses the name and looks up the xt. It reads `off` back out of the bytes at that xt, the displacement of the `[r13+off]` move, and compiles a store of TOS to the same place. The machine code is the record of the offset. It does not compile a call to the value. The same store is appended on an open line and inside a colon body. On an open line the `n` in front of `to` is still in scratch, and `]` runs the store. Inside a colon body the store stays in the definition.

```
off [r13] rax mov,      \ mov [r13+off], rax
rax -8 [rbp] mov,
rbp -8 #add,
```

A missing name leaves a positive `rax` and falls into `error`, which quits.

Firth favors `value` over a Forth variable. A Forth variable would be a `constant` whose code pushes a fixed data address, and `@` and `!` would be the r13-relative move. `variable foo` then `10 cells allot` means: `foo` is the constant `'DATA + >DATA` captured at that moment, and `10 cells allot` adds 80 to `>DATA`. Running `foo` pushes that constant. Lookup of `foo` returns the xt of the code that pushes it, the code in the code segment, every time.

## : and ;

`: ( "name" -- )` is immediate. It runs the `]` action so anything in front of it on the line executes and `r12` is the code cursor. It then does the dictionary write `def` does. It does not run `[`. The rest of the line, and later lines, are `compile,` and `number,` into that word, because `r12` is outside scratch and the end-of-line rule leaves it there.

`; ( -- )` is immediate. It appends `ret,` and runs the `[` action. The tokens after `;` on the same line are interpreted. `asm.f` ends every colon definition with this word. It is the other half of `:`, and `core.f` does not yet declare it.

`def` is itself immediate, and its body is a call to `parse` plus stores. `:` can perform that write with `r12` already on code. A call enters the body directly. The nested `parse` still reads the name.

## Two lines

`def double` on a line by itself, with scratch empty. `]` restores the code cursor, the entry records it, `[` aims at scratch again. The next line `rax rax add,` `ret,` is compiled as calls in scratch. End of line: `]` aims `r12` back at `double` and runs the calls, so `add,` and `ret,` append the machine code of `double`.

`: double dup + ;`. `:` runs `]`, records `double` at the code cursor, and leaves `r12` there. `dup` and `+` are positive xts, so `compile,` plants two calls. `;` plants `ret,` and aims `r12` at scratch.

`42 constant answer`. `42` is `number,`, a literal in scratch. `constant` runs `]`: the fragment pushes 42 and `r12` is the code cursor. The body is that same literal plus `ret,`. The entry points at the body. `[` opens scratch.

`42 value cell` allots one cell, stores 42 there, and the verb is the fetch of `[r13+off]`. Running `cell` pushes 42.

`7 to cell` on an open line. `7` compiles a literal into scratch. `to` looks up `cell`, reads `off` from that code, and appends `mov [r13+off], rax` plus a drop. End of line runs that store. Inside a colon definition the identical store stays in the definition.

## Names

| role | in `FIRTH.md` | in `core.f` or `asm.f` |
| --- | --- | --- |
| data-stack base | `SP0` | `DS0` |
| return-stack base | `RP0` | `RS0` |
| literal hook | `>NUMBER` | `>NUMBER,` |
| immediate hook | `>EXECUTE,` | `>EXECUTE` |
| equal branch | | `quit` writes `#je,`, `asm.f` defines `#jz,` |
| header base | the data copy of page 0 | the immediate `'HEADER` loaded into `r13` |

`def` advances with `r14 24 add,`. The immediate form that adds 24 is `r14 24 #add,`. The end-of-line test is `>IN` against `#TIB`. The register form of that compare is `cmp,`. The source writes `rcx rdx #cmp,`, which is the immediate form. `accept` clears `rdx` with `rdx rdx xor`. The assembler word is `xor,`. A bare `[r14]` in `def` is the zero-displacement store `0 [r14] r12 mov,`.
