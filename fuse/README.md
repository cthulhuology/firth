# FUSE 3 for Firth

Run `make firth-fuse` from the repository root. The image loads
`libfuse3.so.3` lazily and targets Linux x86_64, FUSE API 31. It contains the raw
lifecycle/session bindings, guarded policy dispatcher, configuration filesystem,
and serial epoll receive/process example from `~/forth/fuse`.

To mount the example in a directory you own:

```sh
mkdir -p /tmp/firth-config
./firth-fuse 's" /tmp/firth-config" fuse-serve bye'
```

In another terminal:

```sh
cat /tmp/firth-config/constants/name
cat /tmp/firth-config/parameters/enabled
printf 'off\n' > /tmp/firth-config/parameters/enabled
cat /tmp/firth-config/stats/opens
fusermount3 -u /tmp/firth-config
```

`fuse-serve-epoll` selects the custom epoll loop instead. Both entry points take a
counted mount path and remain in the foreground until unmounted. Cleanup removes
installed signal handlers, unmounts, destroys the filesystem, and frees libfuse's
argument copies, including partial-open failures. Mounting requires `/dev/fuse`
and the host's normal FUSE mount permission.

The dispatcher exposes the original deferred `fuse-getattr`, `fuse-readlink`,
`fuse-open`, `fuse-read`, `fuse-write`, `fuse-truncate`, `fuse-release`,
`fuse-readdir`, and `fuse-poll` contracts. Install handlers with `is`, then call
`operations fuse-callbacks!` on a `/fuse-operations` allocation. Custom operations
can use `fuse-op!`. Handler exceptions are caught, reported, and converted to
negative EIO before returning to C. Directory fillers are called indirectly
through Firth's native C-call ABI.

Keep borrowed paths and buffers only for the current callback. Return a byte
count, zero, or negative errno. The default dispatcher and locals use one Forth
thread; concurrent or reentrant callback policies are unsupported. Do not use
`fuse_loop_mt`. Embedding applications can use the session/fd helpers and their
own signal policy instead of the foreground driver.

The ordinary image suite compiles `tests/fuse_abi.c` against the installed FUSE 3
headers, checks structure sizes/offsets and lifecycle calls, and runs 46 real
C-to-Forth policy checks. It also tests exception containment. These checks do
not require a mount. Mounted read/write/shutdown checks are separate and require
the host capability described above.
