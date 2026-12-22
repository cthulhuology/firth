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

Words that parse a name or move the cursor are marked this way, so `execute` runs them before the next token. That set is `def`, `:HEADER`, `immediate`, `constant`, `value`, `to`, `[`, `]`, `:`, and `;`. `immediate` is marked by storing its own xt negative. After that, the word `immediate` marks the others. The helpers `>scratch`, `scratch>`, `const,`, `,stub`, `@d`, `!d`, and `tailcall`, and every verb a `constant` or `value` creates, are ordinary words — only the defining words are immediate.

## The bytes

The dictionary records where a verb's code is. It does not record a second copy of what that code means. Anything that needs the offset of a `value`, the literal inside a `constant`, or the target of a call reads the bytes at `rbx` plus the xt and trusts them. A `value` keeps `off` in the immediate of its shadow constant; `to` reaches the setter and `'` reaches the shadow by a fixed distance from the getter, not from a second table. A later rewrite of those bytes is the new truth. The reader sees the rewrite.

Peephole edits are part of that. A tail call is one. `compile,` plants `E8 rel32`. When that call is the last action of a verb, `;` would next plant `ret` (`C3`). The call opcode becomes `E9`, a `jmp` with the same displacement, and the `ret` is not planted. The callee returns straight to the caller's caller. The same pass can fold other local instruction patterns. The edited bytes are what lookup's xt points at, and what the next reader decodes.

## The emission cursor

`r12` is the only cursor the kernel writes through. `compile,`, `lit,`, `,code`, and the assembler all append there.

The assembler sees the same address as a base and an offset. In `asm.f` those are the verbs `'code` and `'c`, and `,c` stores a byte at the address `'code` leaves plus the offset `'c` leaves, then advances `'c` with `to`. In the header the same pair is `'CODE` and `>CODE` while code is selected, and `'SCRATCH` and a scratch offset while a line is being gathered. The invariant is `r12 = base + offset`. `[` and `]` move the base, the offset, and `r12` together by running those verbs and `to`.

`>SCRATCH` is the whole of the state. It holds the saved code cursor while emission is diverted to scratch, and `0` while emission is on code. That one cell is both the save slot and the mode flag, so neither `[` nor `]` has to range-test `r12` against the scratch page. `r12` itself stays the single live cursor; the kernel does not maintain a separate `>CODE`.

Two plain helpers carry the bodies, because the assembler only branches to a defined word, not to a local label. Each of `[` and `]` is then a one-line guard that tail-jumps to its helper:

`>scratch` saves `r12` into `>SCRATCH` and sets `r12` to `'SCRATCH`. `scratch>` plants a `ret` at the fragment end, loads `r12` from `>SCRATCH`, zeros `>SCRATCH`, and calls `'SCRATCH`.

`[`, immediate, reads `>SCRATCH`. If it is `0` the kernel is on code, so `[` tail-jumps `>scratch` to divert. If it is non-zero the kernel is already diverted and `[` leaves the save alone and returns. The following tokens are ordinary calls and literals compiled into the scratch page. Immediate words still run at once.

`]`, immediate, reads `>SCRATCH`. If it is non-zero `]` tail-jumps `scratch>`: the `ret` is planted, `r12` becomes the saved code cursor, `>SCRATCH` is cleared, and `'SCRATCH` is called. The call happens after `r12` is the code cursor, so a mnemonic that runs inside the fragment appends to code; emitters advance `r12`, and that advanced address is the code cursor after the return. If `>SCRATCH` is `0`, `r12` is already on code — a colon body, no fragment — and `]` returns. An empty fragment is not a special case: `scratch>` plants its `ret` at `'SCRATCH` and calls it, which runs a single `ret` and is a no-op.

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

All three are immediate. `constant` and `value` need the value now, so each starts with the `]` action: the fragment in front runs, `rax` is `n`, and `r12` is the code cursor. They lay code at `r12`, record a name, and run the `[` action. `to` is different. It lays no body and switches no mode. It plants one call at the current cursor, which is scratch on an open line and the colon body inside a definition.

Four facts drive this section, and the scratch model makes all four fall out of words that already exist:

1. The value in front is compiled code in scratch, not a stack cell. `number,` planted it; nothing has run it. `execute` already dropped the xt, so `rax` is the previous top, not `n`. Only after `]` runs the fragment is `rax = n`. Reading `n` off the stack without running `]` is the mistake that looks right and never works.
2. A body whose bytes depend on a runtime number is assembled by the word as it runs, through `r12`, the same way `def` and `,code` already write. You cannot spell `off [r13] mov,` in the source, because that bakes the `off` that existed while `core.f` was assembled, not the `>DATA` of the definition.
3. The bytes are the record. A `constant` carries `n` as its immediate. A `value`'s offset into `'DATA` is carried by an unnamed shadow constant. `to` and `'` recover what they need from the fixed layout of that code, not from a second table.
4. `constant` and `value` are a matched `] … [`. `to` touches neither.

### helpers

Four plain (non-immediate) words carry the weight. They are defined above `constant`.

`const, ( n -- )` emits an unnamed constant verb at `r12` — `push ; mov rax, n ; ret` — and drops `n`. It is 19 bytes, the same length for every `n`, because the number is always a 64-bit immediate. That fixed length is what lets `'` find a shadow by subtraction.

```
def const, ( n -- )
    rcx $08C5834800458948 #mov,   \ push:  mov [rbp],rax ; add rbp,8
    0 [r12] rcx mov,
    r12 8 #add,
    rcx $B848 #mov,               \ mov rax, imm64   (opcode 48 B8)
    0 [r12] rcx movl,
    r12 2 #add,
    0 [r12] rax mov,              \ the imm64 is n
    r12 8 #add,
    rcx $C3 #mov,                 \ ret,
    0 [r12] rcx movb,
    r12 1 #add,
    rax -8 [rbp] mov,             \ drop n
    rbp -8 #add,
    ret,
```

`@d ( off -- n )` and `!d ( n off -- )` are the data-relative fetch and store. The shadow pushes an offset into `'DATA`; these add `r13`:

```
def @d ( off -- n )
    rdx r13 mov,
    rdx rax add,
    rax 0 [rdx] mov,
    ret,

def !d ( n off -- )
    rdx r13 mov,
    rdx rax add,            \ rdx = r13 + off
    rax -8 [rbp] mov,       \ rax = n, drop off
    rbp -8 #add,
    0 [rdx] rax mov,        \ [r13+off] = n
    rax -8 [rbp] mov,       \ drop n
    rbp -8 #add,
    ret,
```

`,stub ( shadow target -- )` emits a two-instruction verb at `r12` — `call shadow ; jmp target` — and drops both. It is 10 bytes, `E8 rel32` then `E9 rel32`. The `jmp` is a tail call: `target` returns straight to the stub's caller.

```
def ,stub ( shadow target -- )
    rcx $E8 #mov,
    0 [r12] rcx movb,
    rdx -8 [rbp] mov,        \ rdx = shadow
    rcx r12 mov,
    rcx 5 #add,
    rdx rcx sub,             \ rel32 = shadow - (r12+5)
    1 [r12] rdx movl,
    r12 5 #add,
    rcx $E9 #mov,
    0 [r12] rcx movb,
    rcx r12 mov,
    rcx 5 #add,
    rax rcx sub,             \ rel32 = target - (r12+5)
    1 [r12] rax movl,
    r12 5 #add,
    rax -16 [rbp] mov,       \ drop shadow and target
    rbp -16 #add,
    ret,
```

### constant

`constant ( n "name" -- )` builds a verb that pushes `n`. Run the fragment, record the name at the code cursor, lay the body, reopen scratch.

```
def constant ( n "name" -- )
    offset ] #call,         \ run the fragment: rax = n, r12 -> code
    offset def #call,        \ parse the name, lay the dict entry (xt = r12)
    offset const, #call,     \ emit  push ; mov rax,n ; ret   (consumes n)
    offset [ #call,          \ reopen scratch
    ret,
immediate
```

`def` records `xt = r12`, the address `const,` is about to write at. `const,` consumes the `n` the fragment left, so the net data-stack effect is `( n -- )`, and the fragment's push is balanced by `const,`'s drop.

### value

`value ( n "name" -- )` lays three verbs back to back and names the middle one. All three are fixed length, so the other two are a fixed distance from the name:

| artifact | body | size |
| --- | --- | --- |
| shadow | `push ; mov rax, off ; ret` (a `const,` of `off`) | 19 |
| get | `call shadow ; jmp @d` | 10 |
| set | `call shadow ; jmp !d` | 10 |

The dictionary entry points at **get**. A bare `myvalue` is an ordinary word, so `eval`'s `compile,` step plants a call to it, and get fetches the current contents of the cell. `off` is `>DATA` at definition time; `value` seeds the cell with `n` and advances `>DATA` by 8. The shadow is the one piece of `off`'s record, so `'` and `to` never read the fetch or store bytes — they index the fixed layout.

```
def value ( n "name" -- )
    offset ] #call,               \ run the fragment: rax = n, r12 -> code
    r10 >DATA [r13] mov,          \ off = data frontier
    rdx r13 mov,
    rdx r10 add,
    0 [rdx] rax mov,              \ [r13+off] = n
    rdx r10 mov,
    rdx 8 #add,
    >DATA [r13] rdx mov,          \ >DATA += 8
    rax -8 [rbp] mov,             \ drop n
    rbp -8 #add,

    0 [rbp] rax mov,              \ push off
    rbp 8 #add,
    rax r10 mov,
    offset const, #call,          \ 1) shadow: const, of off

    offset def #call,             \ name the getter (xt = r12 = get stub)

    rcx r12 mov,
    rcx 19 #sub,                  \ shadow is |const| bytes back
    rdx ' @d #mov,
    rdx rbx add,                  \ @d absolute
    0 [rbp] rax mov, rbp 8 #add, rax rcx mov,   \ push shadow
    0 [rbp] rax mov, rbp 8 #add, rax rdx mov,   \ push @d
    offset ,stub #call,           \ 2) get: call shadow ; jmp @d

    rcx r12 mov,
    rcx 29 #sub,                  \ shadow is |const|+|get| bytes back
    rdx ' !d #mov,
    rdx rbx add,                  \ !d absolute
    0 [rbp] rax mov, rbp 8 #add, rax rcx mov,
    0 [rbp] rax mov, rbp 8 #add, rax rdx mov,
    offset ,stub #call,           \ 3) set: call shadow ; jmp !d

    offset [ #call,               \ reopen scratch
    ret,
immediate
```

`' @d` and `' !d` resolve when `core.f` is assembled: they are the org-relative xts of the two helpers, loaded as immediates and fixed up to absolute with `rbx`. `@d`, `!d`, `const,`, and `,stub` are defined above `value`.

### to

`to ( n "name" -- )` looks up the getter, derives the setter (a fixed `|get|` = 10 bytes past it), and plants `call setter` at the current cursor. It never runs the fragment and never switches modes, so the identical call is compiled whether `7 to cell` sits on an open line or inside a colon body. On an open line the planted call lands in scratch and runs at end of line; inside a definition it stays in the body.

```
def to ( n "name" -- )
    offset lookup #call,      \ rax = getter xt, 0 if unknown
    rax rax test,
    offset quit #jz,          \ unknown name: abandon the line
    rdx rax mov,
    rdx rbx add,
    rdx 10 #add,              \ setter = rbx + getter + |get|
    rax -8 [rbp] mov,         \ drop the cell lookup pushed
    rbp -8 #add,
    rcx $E8 #mov,             \ plant  call setter  at r12
    0 [r12] rcx movb,
    rcx r12 mov,
    rcx 5 #add,
    rdx rcx sub,              \ rel32 = setter - (r12+5)
    1 [r12] rdx movl,
    r12 5 #add,
    ret,
immediate
```

`5 to myvalue` compiles a literal `5` and then `call set`. When that runs, set calls the shadow for `off`, and `!d` stores `5` at `[r13+off]`. The unknown-name path jumps to `quit`; routing it through `>ERROR` with the offending token is left open, because `execute` pushes `-1` after an immediate word and would mask the error step.

### '

`' ( "name" -- xt )` ticks a value's shadow. The getter is the dictionary entry; the shadow is the constant `|const|` = 19 bytes before it, so the xt is pure arithmetic:

```
    \ shadow xt = getter xt - 19
```

Because every shadow/get/set is fixed length, this is a compile-time constant. `' myvalue` yields a verb that pushes the cell's offset in `'DATA` — the hook for address arithmetic and for a `variable`-style word, where `'DATA`-relative `@` and `!` sit on top of the shadow. (Generalizing `'` to non-values, which carry no shadow, is still open.)

Firth favors `value` over a Forth variable. A variable is this same shape read through its shadow: `' foo` is the offset, `10 cells allot` adds 80 to `>DATA`, and `@` and `!` are the `r13`-relative move. Lookup of `foo` returns the xt of the getter, the code in the code segment, every time.

## : and ;

`:` and `;` are the high-level pair, the way `def` and the assembler mnemonics are the low-level pair. Three properties set them apart from a traditional Forth, and all three come free from the architecture rather than from extra machinery.

**No smudge, so recursion is free.** `def` publishes the dictionary entry before the body is compiled — `>LAST` points at the new word immediately. So inside its own body the word is already findable, and `lookup` resolves it. There is no hidden/smudge bit to clear at `;`. ColorForth makes the red word referenceable at once; `def` already does. `: loop ... loop ;` compiles a call to `loop` itself.

**Definitions fall through.** Code, data, and dictionary are separate segments, so the code stream has no header bytes wedged between one body and the next. A body with no trailing `ret` simply continues into the body that follows. `:` does not terminate the previous word or pad anything; it only records a new entry at the current cursor. `start` falling into `exit` is the same fact.

**`;` does not shift state.** The kernel is always compiling — to scratch when interpreting, to code inside a definition — so there is no compile/interpret `STATE` to flip. `;` compiles one thing: a `ret`, or, when the instruction it follows is a `call` to an xt, the peephole rewrites that `call` (`E8`) as a `jmp` (`E9`) and emits no `ret` — a tail call. `;` does not reopen scratch and does not close the definition. A definition stays open until the next `:`/`def` records a new entry (fall-through) or an explicit `[` returns to interpreting.

That one change — `;` is a return, not a terminator — lets several `;` live in one definition and removes most structured-loop words:

- `: test if case1 ; then case2 ;` — the true branch runs `case1` and returns; the false branch skips to `then` and runs `case2`.
- `: finally if case1 else case2 ; then case3 ;` — true runs `case1`, falls through `then` into `case3`, returns; false runs `case2` and returns early, never reaching `case3`.
- `: loop case1 if loop ; then case2 ;` — `case1`, and while it stays true the tail call `loop ;` (now `jmp loop`) repeats; when false, `case2`. A whole loop with no loop word.

### :

`: ( "name" -- )` is `]` then `def`. The `]` runs any pending scratch fragment and leaves `r12` on the code cursor — a no-op when a definition is already open. `def` parses the name and writes the entry with `xt = r12`. `:` does not run `[`, so the following tokens, on this line and later lines, are `compile,` and `number,` straight into the body.

```
def : ( "name" -- )
    offset ] #call,
    offset def #call,
    ret,
immediate
```

### ;

`; ( -- )` plants a `ret`, unless the preceding emission was a call, in which case it rewrites that call as a `jmp` in place and plants nothing. It never touches the scratch mode.

The peephole must know the previous instruction was a call, and a byte test (`[r12-5] == E8`) is not safe — a literal's immediate can hold a `0xE8` byte. So `compile,` records the cursor just past every call it plants in `>CALL`, and `;` tail-calls only when `>CALL` still equals `r12`, i.e. nothing was emitted since. `tailcall` clears `>CALL` as it consumes it, so an empty `: b ;` right after a tail-called `: a ... ;` cannot re-fire on `a`'s last instruction.

```
def tailcall ( -- )		\ rewrite the preceding call (E8) as a jmp (E9)
    rcx $E9 #mov,
    -5 [r12] rcx movb,
    rcx rcx xor,
    >CALL [r13] rcx mov,	\ consume it; a following ; must not re-fire
    ret,

def ; ( -- )
    rcx >CALL [r13] mov,
    r12 rcx cmp,
    offset tailcall #jz,	\ last emission was a call -> tail-call it
    rcx $C3 #mov,		\ else plant a ret
    0 [r12] rcx movb,
    r12 1 #add,
    ret,
immediate
```

`compile,` (still a stub) owes `;` one instruction: `>CALL [r13] r12 mov,` after it advances `r12` past the call. Until it does, `>CALL` never matches and `;` always plants a plain `ret` — the safe default.

Only regular colon words are compiled as calls (through `compile,`) and so are eligible for the tail-call. The arithmetic, logic, and stack primitives (`+`, `-`, `dup`, `drop`, `and`, …) are immediate compiling words — like SwiftForth `code` words they inline their own assembly through the execute step and never set `>CALL`, so `;` always plants a plain `ret` after them. The tail-call fires only on a trailing call to a *called* word, such as the recursive `loop`.

The dictionary write is factored into `entry, ( "name" -- )`: `parse` plus the three cell stores, no mode change. `def` is `] entry, [` — flush the previous body to code, record the entry with `r12` on the code cursor, reopen scratch for the mnemonic body. `:` is `] entry,` — same flush and record, but no reopen, so the colon body compiles straight into code. `constant` and `value` call `entry,` directly, between their own `]` and `[`. Because `def` references `]`, `entry,`, and `[`, those are ordered ahead of it in `core.f`, which is also the order the cross-compile's target dictionary is built in.

## Two lines

`def double` on a line by itself, with scratch empty. `]` restores the code cursor, the entry records it, `[` aims at scratch again. The next line `rax rax add,` `ret,` is compiled as calls in scratch. End of line: `]` aims `r12` back at `double` and runs the calls, so `add,` and `ret,` append the machine code of `double`.

`: double dup + ;`. `:` runs `]`, records `double` at the code cursor, and leaves `r12` there. `dup` and `+` are immediate compiling primitives — each inlines its own machine code (`dup` a push-copy, `+` an `add` of nos into tos then an inline nip), so neither plants a call. `;` finds no trailing call (`>CALL` ≠ `r12`) and plants a plain `ret`. The body is fully inline: `<dup> <+> ret`. `r12` stays on code; the definition stays open.

`42 constant answer`. `42` is `number,`, a literal in scratch. `constant` runs `]`: the fragment pushes 42 and `r12` is the code cursor. The body is that same literal plus `ret,`. The entry points at the body. `[` opens scratch.

`42 value cell` allots one cell, seeds it with 42, and lays three verbs: a shadow (`-- off`), a getter (`call shadow ; jmp @d`), and a setter (`call shadow ; jmp !d`). `cell` names the getter. Running `cell` pushes 42.

`7 to cell` on an open line. `7` compiles a literal into scratch. `to` looks up `cell`, adds `|get|` to reach the setter, and appends `call set` into scratch. End of line runs it: the setter fetches `off` from the shadow and `!d` stores 7. Inside a colon definition the identical call stays in the definition.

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
