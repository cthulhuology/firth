# Error recovery

The header is a block of system values at fixed offsets from a base. `r13` is the live base. A second base, the shadow, holds the same offsets with the last known good cells. On a language error or a caught signal the shadow is copied onto the live block and control enters `quit`. `quit` then reloads `rsp` and `rbp` from the restored `RS0` and `DS0`.

The dictionary does not grow a second set of names for the backup. Restore uses the offsets already in the header, against the other base.

## What the earlier experiments mixed

`~/forth/native` and `~/forth/experiment` each used `mprotect` and a thing called a snapshot, and the two jobs grew into each other.

In `native`, `image.seal` is the barrier. `image.protect` calls `mprotect`: unused reservation `PROT_NONE`, header, dictionary and source read-only, code read-execute. A store into a sealed page is `SIGSEGV`. The same signal is a stack guard, because the data, return, native, signal and floating-point stacks are wrapped in `PROT_NONE` pages. `recovery.save` copies the compiler context and those stacks to `recovery.snapshot.offset` inside the private context, and `recovery.run` restores that copy after a fault. Separately, `snapshot.publish` writes a numbered on-disk ELF checkpoint, and the editor calls `image.seal` and `snapshot.publish` on the same image in one step. Breakpoints had to be lifted before a snapshot or an image compare, because the protected bytes and the saved bytes were the same memory. One handler, one name, three jobs: page barrier, in-memory rollback, and durable image checkpoint.

In `experiment`, `kernel/repl.f` copies the live data stack to `C-snapshot` and the return stack to `C-rsnapshot` with `rep movsb` at the start of a command, and skips that copy while `C-defactive` is set so an open definition keeps the checkpoint from before it. `compiler/scratch.f` publishes an anonymous fragment to an executable page and, on return or rollback, replaces that page with a `PROT_NONE` mapping. The plan puts the code-frontier protection policy, the stack checkpoint, and the durable history snapshot in one recovery story. `plan.md` already states the rule that survived: persist offsets, never a register snapshot full of host addresses.

The split here is that rule, and nothing else from those paths.

A snapshot copies the live header block onto the shadow at a safe point. A restore copies the shadow back onto the live block. `mprotect` keeps the shadow read-only between snapshots. It is not a seal on the code, not a guard page that faults into the handler, and not an on-disk image journal. The handler does not snapshot, and it does not change protection. Signal diagnostics, if they are kept, sit on the signal-stack page, the way `native` kept the signal fields outside `recovery.snapshot.offset` so the record survived the rollback.

## The two bases

The live block is the header at `r13`, from offset 0 through `>ERROR` (296 bytes). Every cell in that span is one of the system values: stack bases, segment pointers, cursors, `>LAST`, the input fields, the hook xts.

The shadow is one page, page-aligned, with the same layout. Page 0 of the image is 64 bytes of header and 4032 bytes of padding, and those share a page. `mprotect` applies to a whole page, so a read-only shadow cannot sit in the tail of the live header's page. The padding is the reserved space for the shadow, and the shadow occupies a page of its own.

In the data segment the live header is the first page at `r13`. The next page is the shadow. `>DATA` begins after that shadow page, at offset 8192, so a `value` allotment does not land on the protected page. The rest of the live header's page stays unused. Boot copies the header block to `r13` and to the shadow page, then sets the shadow page read-only.

Code keeps the same offsets either way. `[r13+>LAST]` is the live cell. `[shadow+>LAST]` is the last good cell. A restore is a copy of those 296 bytes from the shadow base to `r13`. `r13` itself does not change, so the verbs that already contain `disp [r13]` keep working.

## Snapshot

A snapshot is taken when the header is consistent, not on each store.

The boot image is the first one, taken as soon as both bases exist. After that, the snapshot is the start of a line whose header is consistent: `quit` has reloaded the stacks, and no colon definition is open. An open definition keeps the snapshot from before `:`, which is what `experiment` did by skipping the copy while `C-defactive` was set. The copy runs live to shadow.

The sequence is the only place protection changes. Mark the shadow writable, copy the 296 bytes, mark it read-only again. Ordinary evaluation does not fault on the live cells, and it does not fault on the shadow because nothing writes there.

Cursors live in the block. `>CODE`, `>DATA`, `>DICT`, `>LAST`, and the hook xts roll back with the copy. Bytes emitted past the restored `>CODE` remain in the code segment and are unused, because execution follows the restored cursors and xts. A snapshot does not rewind the code segment, the dictionary bytes, or the source text. It restores the system values.

## Restore

`error` reports the unknown token from the live input cursors, copies the shadow onto `r13`, and enters `quit`.

A caught signal does not parse and does not report. It copies the shadow onto `r13` and enters `quit`. The handler does not call `mprotect`. The shadow is already readable, and the live page is already writable. A protection change inside the handler is a second fault waiting to happen.

`quit` reloads the stack pointers from the restored `RS0` and `DS0` and opens the next line. The following successful line is the next snapshot. `native` copied the whole data, return and floating-point stacks because a command can overwrite cells under the cursor, and restoring the pointers leaves those cells as the fault left them. This design restores the system values and the stack pointers. It does not copy the stacks.

## Signals

The image already reserves a signal stack at pages 1258–1259. Handlers run on that stack, so a smashed data stack is not the stack the handler uses.

The handlers are installed with the syscall layer. The set is the non-fatal signals we can catch, including:

| signal | fault |
| --- | --- |
| `SIGFPE` | division by zero and the other arithmetic traps |
| `SIGPIPE` | write on a broken pipe |
| `SIGINT` | interrupt |
| `SIGSEGV` | a memory access fault |
| `SIGBUS` | a memory access fault |

One handler serves all of them. It copies the shadow onto the live header and jumps to `quit`. It does not run the scanner, does not allot, and does not take a snapshot.

A nest flag lives on the signal-stack page, not in the header and not in the shadow. The handler sets it before the copy. If a signal arrives while it is set, the handler calls `exit`. A fault in the copy, or a shadow page that will not read, is fatal. Recovery is one level deep.

## What stays unprotected

A wild store can still overwrite the live header, a committed word's code, the dictionary, or the source. The next `error` or caught signal puts the system values back. It does not rebuild those other regions. Protecting every page and mediating every access is the barrier design this note does not repeat.
