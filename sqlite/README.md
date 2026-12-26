# SQLite 3 for Firth

Run `make firth-sqlite` from the Firth repository root. The image is built from
`firth-host` and loads `libsqlite3.so.0` on the first call.

The original open/close, exec, prepare, step/finalize, allocation, column, and
parameter-binding functions are preserved. `sqlite3_prepare_v2`, `sqlite3_reset`,
`sqlite3_clear_bindings`, error/version accessors, column counts, change counts,
row IDs, and busy timeouts are also available.

Firth cells are 64 bits: `sqlite3_column_int64` returns **one** cell and
`sqlite3_bind_int64` accepts one cell. Double values use the independent float
stack. `sqlite3_bind_text` takes the parameter index explicitly, followed by its
text pointer, byte count, and destructor. `SQLITE_TRANSIENT` requests a copy;
`SQLITE_STATIC` requires the caller's bytes to stay alive through statement use.
The usual OK, ROW, DONE, and column-type constants are provided.

```forth

\ Keep the returned database handle in a writable cell.
variable db

\ Open an in-memory database and report the SQLite status.
z" :memory:" db sqlite3_open . cr

\ Close the database before releasing its handle storage.
db @ sqlite3_close . cr

```

Keep statements alive until `sqlite3_finalize`, and release all statements before
closing a database. Raw functions return SQLite status codes; they do not throw.
A callback passed to `sqlite3_exec` must contain its own exceptions before
returning through the C ABI. The native test demonstrates this pattern and
checks signed 64-bit integers, doubles, text, NULL, and a real exec callback.
