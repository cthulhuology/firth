\ SwiftForth x86_64 adapter for the installed ROCr/HSA shared library.
\ No custom C shim: this file owns allocation, loading, packet submission and
\ completion handling. ROCr still implements the underlying KFD/runtime work.
\
\ Typical use, on a single host thread with no concurrent launches:
\   count bytes-per-item gpu-open
\   elf-address elf-size gpu-kernel
\   ... fill optional fields through gpu-arguments ...
\   gpu-launch  gpu-output ...read completed results...  gpu-close
\ gpu-launch waits for completion, so callers can reuse arguments/output after
\ it returns. A timeout leaves in-flight set; the application must exit rather
\ than freeing memory which a GPU might still be using.
\
\ HSA handles are 8-byte structs. Under the x86_64 SysV ABI each passes/returns
\ in one integer register, so these bindings use ordinary SwiftForth cells.
\ HSA enum/status outputs are 32 bits and are read with L@, not cell-wide @.
\ Layout source: /opt/amd/include/hsa/hsa.h, large-model little-endian ABI.
package rdna-hsa

\ ROCr's bundled libdrm must not interpose on Mesa. gpu-context-open loads the
\ system copies with RTLD_GLOBAL before the first HSA call.
library hsa hsa.dll /opt/amd/lib/libhsa-runtime64.so

\ Acquire one ROCr runtime reference before enumeration or other HSA calls.
function: hsa_init ( -- e )

\ Release that reference after queues, signals, objects and buffers are gone.
function: hsa_shut_down ( -- e )
function: hsa_system_get_info ( attribute output -- e )

\ Convert a status into a borrowed NUL-terminated diagnostic string.
\ The second argument is the address of a pointer-sized result slot.
function: hsa_status_string ( e a -- e )

\ Visit every CPU/GPU agent; cb is a native callback pointer, a is user data.
function: hsa_iterate_agents ( cb a -- e )

\ Query an agent attribute into caller-provided storage; i selects its type.
function: hsa_agent_get_info ( h i a -- e )

\ Visit the allocation regions associated with an agent.
function: hsa_agent_iterate_regions ( h cb a -- e )

\ Query a region attribute, such as segment or allocation flags.
function: hsa_region_get_info ( h i a -- e )

\ Allocate n bytes in region h; a points to a slot receiving the CPU pointer.
function: hsa_memory_allocate ( h n a -- e )

\ Free the exact allocation pointer returned by hsa_memory_allocate.
function: hsa_memory_free ( a -- e )

\ Grant n agents access to an allocation: agent-handle array, optional flags
\ array (NULL here), then allocation pointer. CPU visibility alone is not enough.
function: hsa_amd_agents_allow_access ( n a a a -- e )

\ Register an existing host span. The returned GPU alias need not equal the
\ host pointer. Its access list grants the selected agent access directly.
function: hsa_amd_memory_lock ( a n a n a -- e )

\ Unlock the ORIGINAL host pointer, after all GPU users and views are gone.
function: hsa_amd_memory_unlock ( a -- e )

\ Wrap an in-memory ELF byte range in a reader handle returned through a slot.
\ Keep those ELF bytes alive until the reader is destroyed after loading.
function: hsa_code_object_reader_create_from_memory ( a n a -- e )

\ Release the reader; a frozen executable has its own loaded code/resources.
function: hsa_code_object_reader_destroy ( h -- e )

\ Create an executable: profile, float-rounding mode, option string or NULL,
\ then the address receiving the handle. This adapter requests BASE/default.
function: hsa_executable_create_alt ( i i a a -- e )

\ Load reader h into executable h for agent h; the last two pointers are
\ optional loader options and a loaded-object result, both NULL here.
function: hsa_executable_load_agent_code_object ( h h h a a -- e )

\ Finish loading and freeze the executable before looking up dispatch symbols.
function: hsa_executable_freeze ( h a -- e )

\ Find an executable symbol: executable, NUL-terminated name, agent pointer,
\ result-handle pointer. The agent argument is a pointer to a handle, not a handle.
function: hsa_executable_get_symbol_by_name ( h a a a -- e )

\ Query a symbol attribute; attribute 22 returns its 64-bit kernel object.
function: hsa_executable_symbol_get_info ( h i a -- e )

\ Unload executable code/resources after all dispatches using them complete.
function: hsa_executable_destroy ( h -- e )

\ Create a queue: agent, requested slots, type, error callback, callback data,
\ private/group segment hints, and result-pointer slot. We use SINGLE producer.
function: hsa_queue_create ( h n i a a n n a -- e )

\ Destroy a queue only when this adapter has no outstanding dispatch.
function: hsa_queue_destroy ( a -- e )

\ Atomically advance the queue write index by n and return the old index.
\ This reserves a ticket; it does not publish a valid packet or ring a doorbell.
function: hsa_queue_add_write_index_relaxed ( a n -- u )

\ Create a signal: initial value, consumer count, consumer array, result slot.
\ A zero consumer count/NULL array permits all agents to access it.
function: hsa_signal_create ( n n a a -- e )

\ Destroy a signal after no queued operation can still access its handle.
function: hsa_signal_destroy ( h -- e )

\ Release-store a signal value. Used both to reset completion and to ring the
\ queue's doorbell after all packet stores are visible.
function: hsa_signal_store_screlease ( h n -- )

\ Acquire-load a signal. Observing completion zero pairs with the dispatch's
\ release fence, so the host may then read GPU-written output.
function: hsa_signal_load_scacquire ( h -- n )
function: hsa_signal_wait_scacquire ( h condition compare ticks wait-state -- n )

\ Later wrappers belong to raylib again.
library raylib raylib.dll libraylib.so

\ Scratch slot receiving a borrowed diagnostic pointer from hsa_status_string.
variable error-string

\ Consume success (zero); otherwise print ROCr's status/string and THROW -200.
\ Host helpers use this after each status-returning call. Enumeration callbacks
\ return errors to ROCr instead of throwing across the foreign callback boundary.
create diagnostic-newline 10 c, align
: hsa-diagnostic ( address bytes -- ) 2 -rot write drop ;
: check-hsa ( e -- )
   ?dup if s" HSA " hsa-diagnostic dup 0 <# #s #> hsa-diagnostic s" : " hsa-diagnostic
      0 error-string ! error-string hsa_status_string drop
      error-string @ ?dup if zcount hsa-diagnostic then
      diagnostic-newline 1 hsa-diagnostic -200 throw then ;

\ Selected handles survive enumeration. Callback scratch is valid only while
\ the synchronous iterate call is running; this adapter is not reentrant.
variable gpu-agent variable cpu-agent variable arg-region
variable cb-agent variable cb-region variable info

\ Agent visitor, called by ROCr rather than directly by Forth application code.
\ _PARAM_0 is the agent handle; _PARAM_1 (unused) is the user-data pointer.
\ Attribute 17 is DEVICE: CPU=0, GPU=1. Attribute 0 is NAME. Select gfx1151 by
\ runtime name, not by the host CPU's marketing name. Return zero to continue.
: (agent-cb) ( -- e )
   _param_0 cb-agent !
   cb-agent @ 17 info hsa_agent_get_info ?dup if exit then
   info l@ 0= if cb-agent @ cpu-agent ! then
   info l@ 1 = if
      cb-agent @ 0 pad hsa_agent_get_info ?dup if exit then
      pad zcount s" gfx1151" compare 0= if cb-agent @ gpu-agent ! then
   then 0 ;

\ Build the callable C-ABI trampoline passed to hsa_iterate_agents.
callback: (agent-cb) agent-cb

\ CPU-region visitor used by gpu-open. Attribute 0 is SEGMENT (GLOBAL=0);
\ attribute 1 is GLOBAL_FLAGS, whose bit 0 marks kernarg-capable memory.
\ That CPU region supplies host-accessible arguments and experimental output.
: (region-cb) ( -- e )
   _param_0 cb-region !
   cb-region @ 0 info hsa_region_get_info ?dup if exit then
   info l@ 0= if
      cb-region @ 1 info hsa_region_get_info ?dup if exit then
      info l@ 1 and if cb-region @ arg-region ! then
   then 0 ;

\ C-ABI trampoline passed to hsa_agent_iterate_regions.
callback: (region-cb) region-cb

\ Resource slots are zero until acquired and reset to zero after destruction.
\ queue is a CPU pointer to hsa_queue_t; completion/executable/reader/symbol
\ are opaque handles. kernel-object is the dispatch value resolved from .kd.
variable completion-wait
variable initialized variable queue variable completion
variable executable variable reader variable symbol variable kernel-object

\ output-buffer/arguments are allocation pointers, not HSA handles.
\ item-count fixes launch geometry; output-bytes fixes the readback byte range.
variable output-buffer variable arguments variable output-bytes variable item-count

\ packet points into the queue ring. packet-index is the monotonically growing
\ ticket, not the wrapped slot number. in-flight prevents unsafe teardown.
variable packet variable packet-index variable deadline variable in-flight
variable argument-bytes variable kernel-args variable kernel-y
variable grid-y
variable kernel-lds variable workgroup-x
64 constant batch-limit
16 constant independent-limit
create batch-packets batch-limit 64 * allot
create batch-executables batch-limit cells allot
variable batch-buffer variable batch-bindings variable batch-stride
variable batch-count variable batch-active variable chain-active
\ Handles bound through gpu-bind remain retained until explicitly unbound.
\ Raw argument writes are still supported for legacy callers, with caller
\ responsibility for any pointers written without gpu-bind.
create bindings 8192 cells allot
bindings 8192 cells erase

\ Fixed-capacity handle registry: records never move, but handles increase on
\ reuse so stale handles cannot refer to a new allocation. A view retains its
\ immediate parent. All operations belong to one serial context/host thread.
\ M4: 28 layers need 56 KV buffers plus ~256 weight views and workspace.
4096 constant buffer-limit
8 cells constant /buffer
create buffers buffer-limit /buffer * allot
buffers buffer-limit /buffer * erase
variable next-buffer-id
\ Record cells: id, host, GPU alias, bytes, kind(1 owned/2 locked/3 view),
\ parent handle, child count, GPU access bits (read=1/write=2).
\ Zero id marks an unused slot. Registered spans default to GPU read-only.
: idle ( -- )
   in-flight @ s" outstanding GPU work" ?err ;
: context? ( -- )
   initialized @ 0= s" GPU context is not open" ?err idle ;
: buffer-record ( handle -- record )
   {: handle | rec :} handle 0> 0= s" invalid GPU buffer handle" ?err
   handle 1- buffer-limit mod /buffer * buffers + to rec
   rec @ handle <> s" stale GPU buffer handle" ?err rec ;
: bound? ( handle -- flag )
   {: handle :}
   bindings argument-bytes @ 8 / cells bounds ?do i @ handle = if true unloop exit then cell +loop
   batch-count @ if batch-bindings @ batch-count @ argument-bytes @ 8 / cells * bounds ?do
      i @ handle = if true unloop exit then cell +loop then false ;
: batch-executable? ( record -- flag )
   {: record :} batch-count @ 0 ?do batch-executables i cells + @ record = if true unloop exit then loop false ;
: unused-buffer ( -- record )
   buffers buffer-limit /buffer * bounds do
      i @ 0= if i unloop exit then
   /buffer +loop true s" GPU buffer registry full" ?err 0 ;
: identify-buffer ( record -- handle )
   1 next-buffer-id +! dup buffers - /buffer / 1+
   next-buffer-id @ buffer-limit * + dup rot ! ;
public
\ Optional host observer; values are counts/bytes, never device timestamps.
\ 0 allocate,1 free,2 register,3 unregister,4 executable hit,
\ 5/6 executable load begin/end,7 dispatch begin,8 wait begin,9 completed.
\ 10/11 allocate API,12/13 free API,14/15 lock API,16/17 unlock API,
\ 18/19 access-grant API; 20/21 buffer wrapper,22/23 lock wrapper,
\ 24/25 free wrapper,26/27 view wrapper (each begin/end).
\ 28/29 additional submitted/completed kernel packets; 30 actual doorbell,
\ 31 ordered kernel packets,32 submitted batch size (including serial=1).
: ignore-profile 2drop ;

defer gpu-profile ['] ignore-profile is gpu-profile
\ Ordered scopes drain before CPU access or retiring a staged resource.
\ Ignore a retired slot before the real retirement policy is installed.
: ignore-retire drop ;

defer gpu-retire ['] ignore-retire is gpu-retire
defer gpu-host-sync ['] noop is gpu-host-sync
defer gpu-chain-join ['] noop is gpu-chain-join
private
: release-buffer ( record -- )
   {: rec :}
   rec 6 cells + @ s" GPU buffer still has views" ?err
   rec 4 cells + @ case
      1 of 12 0 gpu-profile rec cell+ @ hsa_memory_free 13 0 gpu-profile check-hsa
         1 rec 3 cells + @ gpu-profile endof
      2 of 16 0 gpu-profile rec cell+ @ hsa_amd_memory_unlock 17 0 gpu-profile check-hsa
         3 rec 3 cells + @ gpu-profile endof
      3 of -1 rec 5 cells + @ buffer-record 6 cells + +! endof
   endcase rec /buffer erase ;

\ Bounded per-context executable retention. Exact ELF comparison follows a
\ word-wise bucket signature; collisions never select different code.
256 constant executable-limit
262144 constant executable-byte-limit
9 cells constant /executable
create executables executable-limit /executable * allot
executables executable-limit /executable * erase
variable active-executable variable replacement
variable executable-hits variable executable-loads variable executable-evictions variable retained
: ef cells + ;
: executable-signature ( address bytes -- signature )
   {: address bytes | signature :} $cbf29ce484222325 to signature
   bytes 8 / 0 ?do signature address i 8 * + @ xor $100000001b3 * to signature loop
   bytes 7 and 0 ?do signature address bytes 8 / 8 * + i + c@ xor $100000001b3 * to signature loop signature ;
: cached-executable ( address bytes signature -- record|0 )
   {: address bytes signature | record :}
   executable-limit 0 do executables i /executable * + to record
      record @ if record 3 ef @ if record cell+ @ bytes = record 2 ef @ signature = and if
         address bytes record @ bytes compare 0= if record unloop exit then then then then loop 0 ;
: discard-executable ( record -- )
   {: record :} record batch-executable? s" executable retained by GPU batch" ?err
   record 3 ef @ ?dup if hsa_executable_destroy check-hsa
      0 record 3 ef ! -1 retained +! then
   record @ ?dup if free throw 0 record ! then record /executable erase ;
: detach-executable
   idle
   \ An interrupted uncached load is still owned by the active slot.
   active-executable @ 0= if executable @ ?dup if hsa_executable_destroy check-hsa then then
   0 executable ! 0 active-executable !
   0 kernel-object ! 0 kernel-args ! 0 kernel-y ! 0 kernel-lds ! 32 workgroup-x !
   reader @ ?dup if hsa_code_object_reader_destroy check-hsa 0 reader ! then ;
: clear-executables
   detach-executable executable-limit 0 do executables i /executable * + discard-executable loop
   0 replacement ! 0 executable-hits ! 0 executable-loads ! 0 executable-evictions ! ;
: executable-slot ( -- record )
   executable-limit 0 do executables i /executable * + dup @ 0= if unloop exit then drop loop
   executables replacement @ /executable * +
   replacement @ 1+ executable-limit mod replacement !
   dup discard-executable 1 executable-evictions +! ;
: select-executable ( record -- )
   {: record :} record active-executable ! record 3 ef @ executable ! record 4 ef @ kernel-object !
   record 5 ef @ kernel-args ! record 6 ef @ kernel-lds ! record 7 ef @ kernel-y ! ;

: load-executable ( address bytes record -- )
   {: address bytes record :}
   address 456 + l@ kernel-args !
   address 448 + l@ kernel-lds !
   address 500 + l@ $100 and kernel-y !
   record if record @ else address then bytes
   reader hsa_code_object_reader_create_from_memory check-hsa
   0 0 0 executable hsa_executable_create_alt check-hsa
   executable @ gpu-agent @ reader @ 0 0 hsa_executable_load_agent_code_object check-hsa
   executable @ 0 hsa_executable_freeze check-hsa
   executable @ z" experiment.kd" gpu-agent symbol hsa_executable_get_symbol_by_name check-hsa
   symbol @ 22 kernel-object hsa_executable_symbol_get_info check-hsa
   reader @ hsa_code_object_reader_destroy check-hsa 0 reader !
   1 executable-loads +!
   record if executable @ record 3 ef ! kernel-object @ record 4 ef !
      kernel-args @ record 5 ef ! kernel-lds @ record 6 ef ! kernel-y @ record 7 ef !
      record active-executable ! 1 retained +! then ;

public

: rdna-error ( error -- )
   dup -2 = if drop @errmsg hsa-diagnostic else
      dup >r abs 0 <# #s r> sign #> hsa-diagnostic then
   diagnostic-newline 1 hsa-diagnostic ;

\ Allocate a reusable host-visible, GPU-accessible buffer, independent of the
\ output compatibility wrapper. Caller owns its handle until free/close.
: gpu-buffer-base ( bytes -- handle )
   20 0 gpu-profile context? dup 0> 0= s" invalid GPU allocation size" ?err
   unused-buffer {: bytes rec :}
   10 0 gpu-profile arg-region @ bytes rec cell+ hsa_memory_allocate
   11 0 gpu-profile check-hsa 0 bytes gpu-profile
   \ Record ownership before granting access, so gpu-close can recover failures.
   1 rec 4 cells + ! bytes rec 3 cells + ! 3 rec 7 cells + !
   rec identify-buffer
   rec cell+ @ rec 2 cells + !
   18 0 gpu-profile 1 gpu-agent 0 rec cell+ @ hsa_amd_agents_allow_access
   19 0 gpu-profile check-hsa 21 0 gpu-profile ;

\ Register borrowed host storage without taking ownership of its mapping.
\ The owner MUST keep it mapped until this handle is freed. Avoid overlapping
\ registrations; derive checked views from a single registered owner instead.
\ GPU access is declared read-only; owned buffers supply checked outputs.
\ No CPU reads/writes are allowed during dispatch (coarse-grained contract).
defer gpu-buffer ['] gpu-buffer-base is gpu-buffer
: gpu-lock ( host bytes -- handle )
   22 0 gpu-profile context? unused-buffer {: host bytes rec :}
   host 0> 0= bytes 0> 0= or s" invalid host span" ?err
   host bytes + host u< s" host span overflow" ?err
   buffers buffer-limit /buffer * bounds do
      i @ if i 4 cells + @ 3 <> if
         host i cell+ @ i 3 cells + @ + u<
         i cell+ @ host bytes + u< and s" overlapping GPU registration" ?err
      then then
   /buffer +loop
   14 0 gpu-profile host bytes gpu-agent 1 rec 2 cells + hsa_amd_memory_lock
   15 0 gpu-profile check-hsa 2 bytes gpu-profile
   host rec cell+ ! bytes rec 3 cells + ! 2 rec 4 cells + ! 1 rec 7 cells + !
   rec identify-buffer 23 0 gpu-profile ;

\ Make an offset/length view, retaining its parent. Subtraction avoids an
\ offset+length overflow; zero-byte views are valid but cannot bind FP32 data.
: gpu-view-base ( parent offset bytes -- handle )
   26 0 gpu-profile context? unused-buffer >r 2 pick buffer-record r>
   {: parent offset bytes owner rec :}
   offset 0< bytes 0< or s" negative GPU view range" ?err
   offset owner 3 cells + @ > s" GPU view offset outside buffer" ?err
   bytes owner 3 cells + @ offset - > s" GPU view outside buffer" ?err
   owner cell+ @ offset + rec cell+ !
   owner 2 cells + @ offset + rec 2 cells + !
   bytes rec 3 cells + ! 3 rec 4 cells + ! parent rec 5 cells + !
   owner 7 cells + @ rec 7 cells + !
   1 owner 6 cells + +! rec identify-buffer 27 0 gpu-profile ;

\ Release a buffer or view. A parent with live views cannot be released.
defer gpu-view ['] gpu-view-base is gpu-view
: gpu-free-base ( handle -- )
   24 0 gpu-profile context? dup {: handle :}
   handle gpu-retire handle bound? s" GPU buffer is still bound to kernargs/batch" ?err buffer-record release-buffer 25 0 gpu-profile ;

defer gpu-free ['] gpu-free-base is gpu-free
\ Rebind a retained alias only when idle and unbound. Parent ownership follows
\ the actual alias; no registry slot, physical memory or mapping is released.
: gpu-alias! ( parent offset bytes alias -- )
   context? {: parent offset bytes alias | owner rec ancestor :}
   parent to ancestor
   begin ancestor while
      ancestor alias = s" GPU alias cycle" ?err
      ancestor buffer-record dup 4 cells + @ 3 = if 5 cells + @ else drop 0 then to ancestor
   repeat
   alias buffer-record to rec parent buffer-record to owner
   rec 4 cells + @ 3 <> s" expected GPU alias" ?err
   rec 6 cells + @ s" GPU alias still has children" ?err
   alias gpu-retire alias bound? s" GPU alias is bound" ?err
   offset 0< bytes 0< or s" negative GPU alias span" ?err
   offset owner 3 cells + @ > s" GPU alias offset" ?err
   bytes owner 3 cells + @ offset - > s" GPU alias length" ?err
   -1 rec 5 cells + @ buffer-record 6 cells + +!
   1 owner 6 cells + +! parent rec 5 cells + !
   owner cell+ @ offset + rec cell+ ! owner 2 cells + @ offset + rec 2 cells + !
   bytes rec 3 cells + ! owner 7 cells + @ rec 7 cells + ! ;
: gpu-handle-slot ( handle -- index ) dup buffer-record drop 1- buffer-limit mod ;
: gpu-unbound? ( handle -- flag )
   context? {: handle :} handle gpu-retire handle buffer-record 6 cells + @ if false exit then
   handle bound? 0= ;

\ Clear a pointer slot and release its binding before freeing/replacing data.
: gpu-unbind ( argument-offset -- )
   context? dup 0< over 7 and or s" unaligned pointer argument" ?err
   dup argument-bytes @ 8 - > s" pointer argument outside kernargs" ?err
   dup 8 / cells bindings + 0 swap ! arguments @ + 0 swap ! ;

\ Borrow CPU/GPU ranges between launches; never assume these addresses equal
\ for locked memory. Raw pointers become invalid when the handle is released.
: gpu-host-span ( handle -- address bytes )
   context? buffer-record dup cell+ @ swap 3 cells + @ ;
\ Metadata-only span above must not be dereferenced while work is pending.
\ Ordinary host access establishes completion before returning the pointer.
: gpu-host ( handle -- address bytes ) gpu-host-sync gpu-host-span ;
: gpu-address ( handle -- address bytes )
   context? buffer-record dup 2 cells + @ swap 3 cells + @ ;

\ Declared device access, inherited by views. Borrowed registrations are inputs
\ in M0; only owned buffers may be outputs through the checked compute layer.
: gpu-access ( handle -- bits ) context? buffer-record 7 cells + @ ;

\ Bind a live buffer/view's GPU address into an aligned u64 kernarg field.
\ This checks argument bounds; the kernel-specific layer must validate its
\ access span, layout and alias policy. Unbind before freeing a bound handle.
: gpu-bind ( handle argument-offset -- )
   context? {: handle offset :}
   offset 0< offset 7 and or s" unaligned pointer argument" ?err
   argument-bytes @ 8 < offset argument-bytes @ 8 - > or
      s" pointer argument outside kernargs" ?err
   handle gpu-address drop arguments @ offset + !
   handle bindings offset 8 / cells + ! ;

\ Query the actual allocation size, distinct from a kernel's declared size.
: gpu-argument-bytes ( -- bytes ) argument-bytes @ ;

\ Return the host-accessible output byte range. Read after gpu-launch returns;
\ the range belongs to this adapter and becomes invalid after gpu-close.
: gpu-output ( -- address bytes ) output-buffer @ output-bytes @ ;

\ Borrow kernargs between launches (96 bytes with gpu-open). Byte 0 holds output
\ pointer. Native haiku uses the extended layout documented in HAIKU.md.
\ The older integer kernel declares only the first 8 bytes of this allocation.
: gpu-arguments ( -- address ) arguments @ ;

\ Drop a loaded executable and any reader left by an interrupted load sequence.
\ Keep the queue and allocations so gpu-kernel can replace code between frames.
\ Call only when no dispatch using the old kernel is in flight.
: unload-kernel batch-count @ s" executable retained by GPU batch" ?err clear-executables ;
: gpu-kernel-cache-stats ( -- hits loads evictions retained )
   executable-hits @ executable-loads @ executable-evictions @ retained @ ;

\ Release all acquired resources after successful completion. Zero checks make
\ normal repeated close calls harmless. An in-flight/timeout state refuses
\ teardown: its buffers and signal may still be referenced by the device.
: gpu-close
   in-flight @ s" outstanding GPU work: exit the process instead of freeing buffers" ?err
   batch-active @ s" GPU batch still open; abort or join it before close" ?err
   completion @ ?dup if hsa_signal_destroy check-hsa 0 completion ! then
   queue @ ?dup if hsa_queue_destroy check-hsa 0 queue ! then
   unload-kernel
   arguments @ ?dup if hsa_memory_free check-hsa 0 arguments ! then
   output-buffer @ ?dup if hsa_memory_free check-hsa 0 output-buffer ! then
   \ Views can be nested; repeatedly release leaves before their parents.
   buffer-limit 0 do
      buffers buffer-limit /buffer * bounds do
         i @ if i 6 cells + @ 0= if i release-buffer then then
      /buffer +loop
   loop
   bindings 8192 cells erase
   batch-bindings @ ?dup if free throw 0 batch-bindings ! then
   0 batch-buffer ! 0 batch-stride ! 0 batch-count ! false batch-active ! false chain-active !
   0 argument-bytes !
   initialized @ if hsa_shut_down check-hsa 0 initialized ! then ;

\ Open just the serial runtime and a caller-sized kernarg allocation. The
\ region guarantees >=16-byte alignment; M0 kernels require at most 16.
\ Pair even a partially failed open with gpu-close (unless work timed out).
: gpu-context-open ( kernarg-bytes -- )
   initialized @ s" GPU adapter already open" ?err
   preload-host-drm
   dup 8 65537 within 0= s" kernarg allocation must be 8..65536 bytes" ?err
   argument-bytes !
   bindings 8192 cells erase
   hsa_init check-hsa true initialized !
   0 cpu-agent ! 0 gpu-agent ! 0 arg-region !
   agent-cb 0 hsa_iterate_agents check-hsa
   cpu-agent @ 0= gpu-agent @ 0= or s" CPU or gfx1151 HSA agent missing" ?err
   cpu-agent @ region-cb 0 hsa_agent_iterate_regions check-hsa
   arg-region @ 0= s" kernarg allocation region missing" ?err
   arg-region @ argument-bytes @ arguments hsa_memory_allocate check-hsa
   arguments @ 15 and s" kernarg allocation is not 16-byte aligned" ?err
   1 gpu-agent 0 arguments @ hsa_amd_agents_allow_access check-hsa
   arguments @ argument-bytes @ erase
   3 info hsa_system_get_info check-hsa info @ 1000 / 1 max completion-wait !
   32 item-count ! 1 grid-y ! 32 workgroup-x !
   gpu-agent @ 64 1 0 0 0 0 queue hsa_queue_create check-hsa
   1 0 0 completion hsa_signal_create check-hsa ;

\ Compatibility preset: one output, 96-byte args, exact wave32 grid.
: gpu-open ( count bytes-per-item -- )
   over 0> over 0> and 0= s" invalid output dimensions" ?err
   over 32 mod s" item count must be a multiple of 32" ?err
   over 268435456 > s" item count too large" ?err
   {: count stride :}
   stride 1073741824 count / > s" output too large" ?err
   96 gpu-context-open count item-count ! count stride * output-bytes !
   arg-region @ output-bytes @ output-buffer hsa_memory_allocate check-hsa
   1 gpu-agent 0 output-buffer @ hsa_amd_agents_allow_access check-hsa
   output-buffer @ arguments @ ! ;

\ Replace the kernel between completed launches. The ELF must match this
\ adapter's wave32/1-D workitem IDs, argument capacity and zero scratch contract.
\ Fixed LDS is reserved per workgroup; its descriptor count becomes AQL group_bytes.
\ Freeze the executable, resolve experiment.kd, then retain its kernel object.
\ The reader is discarded after loading, so ELF storage may then be reused.
: gpu-kernel ( elf-address elf-size -- )
   context? idle {: address bytes | record signature error :}
   \ This loader accepts our fixed-layout gfx1151 ELF, not arbitrary ELF files.
   bytes 512 < s" truncated native code object" ?err
   address l@ $464c457f <> s" invalid native ELF" ?err
   address 48 + l@ $4a <> s" code object is not gfx1151" ?err
   address 452 + l@ s" private scratch unsupported" ?err
   address 448 + l@ 65536 > s" fixed LDS exceeds 64 KiB" ?err
   address 500 + l@ dup $84 $100 or invert and
      swap $84 and $84 <> or s" unsupported system register configuration" ?err
   address 504 + w@ $408 <> s" unsupported wave/kernarg configuration" ?err
   address 456 + l@ argument-bytes @ > s" kernarg allocation too small" ?err
   address bytes executable-signature to signature
   address bytes signature cached-executable ?dup if
      detach-executable select-executable 1 executable-hits +! 4 0 gpu-profile exit then
   detach-executable 0 to record
   bytes executable-byte-limit <= if
      executable-slot to record bytes allocate throw record !
      address record @ bytes move bytes record cell+ ! signature record 2 ef ! then
   5 0 gpu-profile address bytes record ['] load-executable catch ?dup if
      to error 2drop drop detach-executable
      record if record discard-executable then error throw then 6 0 gpu-profile ;

\ Submit one configured wave32-grid dispatch and wait until its output is host-visible.
\ The producer is a single host thread; each call completes before the next.
\ This serial contract keeps the ring from filling and permits one reused signal.
\
\ hsa_queue_t offsets, in bytes (x86_64 large model):
\    8 base_address: pointer to the packet ring
\   16 doorbell_signal: 64-bit signal handle managed by ROCr
\   24 size: uint32 power-of-two slot count (not bytes)
\
\ Each hsa_kernel_dispatch_packet_t occupies exactly 64 bytes:
\    0 header:u16       2 setup:u16 (grid dimension count)
\    4 workgroup_x:u16  6 workgroup_y:u16  8 workgroup_z:u16
\   10 reserved:u16   12 grid_x:u32      16 grid_y:u32  20 grid_z:u32
\   24 private_bytes:u32                28 group_bytes:u32
\   32 kernel_object:u64                40 kernarg_address:pointer
\   48 reserved:u64                     56 completion_signal:u64
\ Independent dispatch batches. Arguments and binding owners are snapshotted
\ before publication; a common countdown signal joins every packet. Callers
\ must not put producer/consumer kernels in the same independent batch.
private
: batch-bind-bytes argument-bytes @ 8 / cells ;
: batch-prepare
   batch-buffer @ 0= if argument-bytes @ 15 + -16 and dup batch-stride !
      batch-limit * gpu-buffer-base batch-buffer ! then
   batch-bindings @ 0= if batch-bind-bytes batch-limit * allocate throw batch-bindings ! then ;
: stage-packet
   {: | p host device :}
   chain-active @ if
      batch-count @ batch-limit queue @ 24 + l@ min >= if gpu-chain-join then
   else batch-count @ independent-limit >= s" GPU dispatch batch full" ?err then
   active-executable @ 0= s" batch requires retained executable" ?err
   batch-packets batch-count @ 64 * + to p p 64 erase
   batch-buffer @ gpu-host-span drop batch-count @ batch-stride @ * + to host
   batch-buffer @ gpu-address drop batch-count @ batch-stride @ * + to device
   arguments @ host argument-bytes @ move
   bindings batch-bindings @ batch-count @ batch-bind-bytes * + batch-bind-bytes move
   active-executable @ batch-executables batch-count @ cells + !
   workgroup-x @ p 4 + w! 1 p 6 + w! 1 p 8 + w!
   item-count @ p 12 + l! grid-y @ p 16 + l! 1 p 20 + l!
   kernel-lds @ p 28 + l! kernel-object @ p 32 + ! device p 40 + ! completion @ p 56 + !
   $00011402 kernel-y @ if $10000 + then chain-active @ if $100 or then p l! 1 batch-count +! ;
public
: gpu-batch-prepare context? batch-prepare ;
: gpu-batch-begin
   context? batch-active @ s" GPU batch already open" ?err
   argument-bytes @ 7 and s" GPU batch needs cell-aligned arguments" ?err
   batch-prepare 0 batch-count ! false chain-active ! true batch-active ! ;
: gpu-batch-abort
   context? 0 batch-count ! false batch-active ! false chain-active ! ;
: gpu-batch-end
   context? batch-active @ 0= s" GPU batch is not open" ?err
   batch-count @ 0= if false batch-active ! false chain-active ! exit then
   batch-count @ queue @ 24 + l@ > s" GPU batch exceeds queue capacity" ?err
   7 0 gpu-profile 28 batch-count @ 1- gpu-profile
   32 batch-count @ gpu-profile chain-active @ if 31 batch-count @ gpu-profile then
   true in-flight ! completion @ batch-count @ hsa_signal_store_screlease
   queue @ batch-count @ hsa_queue_add_write_index_relaxed packet-index !
   batch-count @ 0 do
      packet-index @ i + queue @ 24 + l@ 1- and 64 * queue @ 8 + @ + packet !
      batch-packets i 64 * + 4 + packet @ 4 + 60 move
      batch-packets i 64 * + l@ packet @ l!
   loop
   queue @ 16 + @ packet-index @ batch-count @ + 1- hsa_signal_store_screlease 30 1 gpu-profile
   8 0 gpu-profile counter 10000 + deadline !
   begin completion @ 2 1 completion-wait @ 1 hsa_signal_wait_scacquire while
      counter deadline @ > if
         s" GPU batch timeout; retaining in-flight storage; exit the process" hsa-diagnostic
         diagnostic-newline 1 hsa-diagnostic true s" GPU batch completion timeout" ?err
      then
   repeat
   false in-flight ! 9 0 gpu-profile 29 batch-count @ 1- gpu-profile
   0 batch-count ! false batch-active ! false chain-active ! ;

: gpu-chain-active? chain-active @ ;
: gpu-chain-begin gpu-batch-begin true chain-active ! ;
: gpu-chain-end
   chain-active @ 0= s" ordered GPU scope is not open" ?err gpu-batch-end ;
: gpu-chain-abort gpu-batch-abort ;
private
: join-chain
   chain-active @ batch-count @ 0<> and if
      gpu-batch-end true batch-active ! true chain-active ! then ;

['] join-chain is gpu-chain-join
: retire ( handle -- )
   context? dup buffer-record drop
   chain-active @ if bound? if gpu-chain-join then else drop then ;

['] retire is gpu-retire
['] gpu-chain-join is gpu-host-sync
public
\ Scopes may borrow an enclosing ordered scope. On failure discard all
\ unsubmitted work; a completion timeout refuses abort and retains ownership.
: gpu-chain-run ( i*x xt -- j*x )
   chain-active @ 0= >r r@ if gpu-chain-begin then
   catch dup if gpu-chain-abort else r@ if gpu-chain-end then then
   r> drop throw ;

: gpu-launch
   context?
   executable @ 0= s" no native kernel loaded" ?err
   kernel-object @ 0= s" kernel load did not complete" ?err
   grid-y @ 1 > kernel-y @ 0= and s" kernel does not enable workgroup Y" ?err
   batch-active @ if stage-packet exit then
   \ Mark memory as potentially busy before submission. Reset the completion
   \ signal to one; the packet processor decrements it when this dispatch ends.
   7 0 gpu-profile 1 in-flight ! completion @ 1 hsa_signal_store_screlease
   \ Reserve one monotonically numbered ticket. Relaxed reservation is enough:
   \ visibility of packet contents comes from the later publication/doorbell.
   queue @ 1 hsa_queue_add_write_index_relaxed packet-index !
   \ slot = ticket & (queue.size - 1); packet = queue.base_address + slot*64.
   \ L@ reads the 32-bit size, @ reads the 64-bit ring pointer. Use the runtime's
   \ actual slot count, which may differ from the requested 64.
   packet-index @ queue @ 24 + l@ 1- and 64 * queue @ 8 + @ + packet !
   \ Keep header/setup untouched while building the body. ROCr initializes free
   \ slot headers as INVALID=1, and the consumer invalidates processed packets.
   \ Clearing the entire packet would expose type 0 (VENDOR_SPECIFIC) too early.
   \ Body zeroes provide reserved fields and zero private scratch bytes.
   packet @ 4 + 60 erase
   \ Whole-wave X workgroup size, written as three uint16 fields. Existing
   \ gpu-dispatch callers use 32; gpu-dispatch-group supports multiple waves.
   workgroup-x @ packet @ 4 + w! 1 packet @ 6 + w! 1 packet @ 8 + w!
   \ Reserve the descriptor's fixed LDS bytes for EACH workgroup. ROCr/CP
   \ rounds hardware allocation granules; dynamic extra LDS is not supported.
   kernel-lds @ packet @ 28 + l!
   \ Grid geometry is physical X x Y x 1, written as uint32 fields.
   \ gpu-open presets Y=1; gpu-dispatch provides explicit physical dimensions.
   item-count @ packet @ 12 + l! grid-y @ packet @ 16 + l! 1 packet @ 20 + l!
   \ kernel-object is ROCr's resolved dispatch object, not the ELF file address
   \ or raw instruction pointer. Kernarg points to our allocated argument block.
   kernel-object @ packet @ 32 + ! arguments @ packet @ 40 + !
   \ Completion is a handle copied into the packet, not a CPU pointer to a cell.
   completion @ packet @ 56 + !
   \ Publish the complete packet with one aligned 32-bit store at byte zero:
   \   low 16 bits (header) = $1402
   \     type=KERNEL_DISPATCH (2) in bits 0..7
   \     barrier bit 8=0 (host already serializes launches)
   \     acquire scope=SYSTEM (2) << 9 = $0400
   \     release scope=SYSTEM (2) << 11 = $1000
   \   high 16 bits (setup) = 1, or 2 when the descriptor enables Y
   \ Together: $00011402 (1-D) or $00021402 (2-D). SYSTEM fences make
   \ arguments visible before
   \ kernel execution and GPU output visible before completion is reported.
   \ On x86_64 an aligned L! is atomic and stores preserve program order. This
   \ supplies release publication here; a weak-memory port needs a real release
   \ primitive. Do not move this store ahead of packet body initialization.
   $00011402 kernel-y @ if $10000 + then packet @ l!
   \ Ring the queue-managed doorbell with the unwrapped ticket, not slot or
   \ ticket+1. The SINGLE queue requires monotonically increasing doorbell values.
   \ This release call follows publication of every field the GPU will consume.
   queue @ 16 + @ packet-index @ hsa_signal_store_screlease
   30 1 gpu-profile 32 1 gpu-profile
   8 0 gpu-profile
   \ ROCr waits on the completion condition and returns promptly when it is
   \ satisfied; unlike a host sleep, the 1 ms hint is not a latency floor.
   \ HSA may return spuriously, so recheck observed zero and the host deadline.
   \ ACTIVE is a latency hint; runtime policy still owns the actual wait state.
   counter 10000 + deadline !
   begin completion @ 2 1 completion-wait @ 1 hsa_signal_wait_scacquire while
      counter deadline @ > if
         s" GPU completion timeout; retaining in-flight storage; exit the process" hsa-diagnostic
         diagnostic-newline 1 hsa-diagnostic true s" GPU completion timeout" ?err
      then
   repeat 0 in-flight ! 9 0 gpu-profile ;

\ Physical geometry with an explicit one-dimensional whole-wave workgroup.
\ Every workgroup is complete: X must be a multiple of threads (32..1024).
\ Logical row/column tails belong inside the kernel; all waves must participate
\ in its barriers even if their output row lies beyond the logical matrix.
: gpu-dispatch-group ( physical-x physical-y threads -- )
   context? {: x y threads :}
   threads 32 1025 within threads 31 and 0= and 0=
      s" workgroup X must be 32..1024 in whole waves" ?err
   x 0< y 0< or x $ffffffff > or y $ffffffff > or
      s" invalid GPU grid" ?err
   x 0= y 0= or if exit then
   x threads mod s" physical X grid must contain complete workgroups" ?err
   y 1 > kernel-y @ 0= and s" kernel does not enable workgroup Y" ?err
   threads workgroup-x ! x item-count ! y grid-y ! gpu-launch ;

\ Compatibility dispatch: one wave/workgroup and the same physical X/Y API.
\ This explicitly restores 32 threads after a prior multi-wave launch.
: gpu-dispatch ( physical-x physical-y -- ) 32 gpu-dispatch-group ;

\ Never serialize ROCr handles, queue pointers, or live ownership records.
error-string cell volatile
gpu-agent cell volatile
cpu-agent cell volatile
arg-region cell volatile
cb-agent cell volatile
cb-region cell volatile
info cell volatile
initialized cell volatile
queue cell volatile
completion cell volatile
executable cell volatile
reader cell volatile
symbol cell volatile
kernel-object cell volatile
output-buffer cell volatile
arguments cell volatile
output-bytes cell volatile
item-count cell volatile
packet cell volatile
packet-index cell volatile
deadline cell volatile
in-flight cell volatile
argument-bytes cell volatile
kernel-args cell volatile
kernel-y cell volatile
grid-y cell volatile
kernel-lds cell volatile
workgroup-x cell volatile
batch-buffer cell volatile
batch-bindings cell volatile
batch-stride cell volatile
batch-count cell volatile
batch-active cell volatile
chain-active cell volatile
next-buffer-id cell volatile
active-executable cell volatile
replacement cell volatile
executable-hits cell volatile
executable-loads cell volatile
executable-evictions cell volatile
retained cell volatile
batch-packets batch-limit 64 * volatile
batch-executables batch-limit cells volatile
bindings 8192 cells volatile
buffers buffer-limit /buffer * volatile
executables executable-limit /executable * volatile

end-package

