\ SQLite 3 bindings for Firth's 64-bit cells and independent float stack.

\ Select the shared library for the following bindings.
library sqlite sqlite.dll libsqlite3.so.0

\ Call SQLite's sqlite3_open entry point.
function: sqlite3_open ( zfilename *db -- i )

\ Call SQLite's sqlite3_prepare entry point.
function: sqlite3_prepare ( db zSQL n *stmt *ztail -- i )

\ Call SQLite's sqlite3_exec entry point.
function: sqlite3_exec ( db zSQL cb a *err -- i )

\ Call SQLite's sqlite3_step entry point.
function: sqlite3_step ( stmt -- i )

\ Call SQLite's sqlite3_finalize entry point.
function: sqlite3_finalize ( stmt -- i )

\ Call SQLite's sqlite3_close entry point.
function: sqlite3_close ( db -- i )

\ Call SQLite's sqlite3_malloc entry point.
function: sqlite3_malloc ( i -- a )

\ Call SQLite's sqlite3_malloc64 entry point.
function: sqlite3_malloc64 ( i -- a )

\ Call SQLite's sqlite3_realloc entry point.
function: sqlite3_realloc ( a i -- a )

\ Call SQLite's sqlite3_realloc64 entry point.
function: sqlite3_realloc64 ( a i -- a )

\ Call SQLite's sqlite3_free entry point.
function: sqlite3_free ( a -- )

\ Call SQLite's sqlite3_msize entry point.
function: sqlite3_msize ( a -- n )

\ Call SQLite's sqlite3_column_blob entry point.
function: sqlite3_column_blob ( stmt i -- a )

\ Call SQLite's sqlite3_column_double entry point.
function: sqlite3_column_double ( stmt i -- %%d )

\ Call SQLite's sqlite3_column_int entry point.
function: sqlite3_column_int ( stmt i -- i )

\ Call SQLite's sqlite3_column_int64 entry point.
function: sqlite3_column_int64 ( stmt i -- n )

\ Call SQLite's sqlite3_column_text entry point.
function: sqlite3_column_text ( stmt i -- a )

\ Call SQLite's sqlite3_column_text16 entry point.
function: sqlite3_column_text16 ( stmt i -- a )

\ Call SQLite's sqlite3_column_value entry point.
function: sqlite3_column_value ( stmt i -- a )

\ Call SQLite's sqlite3_column_bytes entry point.
function: sqlite3_column_bytes ( stmt i -- i )

\ Call SQLite's sqlite3_column_bytes16 entry point.
function: sqlite3_column_bytes16 ( stmt i -- i )

\ Call SQLite's sqlite3_column_type entry point.
function: sqlite3_column_type ( stmt i -- i )

\ Call SQLite's sqlite3_column_name entry point.
function: sqlite3_column_name ( stmt i -- a )

\ Call SQLite's sqlite3_bind_blob entry point.
function: sqlite3_bind_blob ( stmt i a i cb -- i )

\ Call SQLite's sqlite3_bind_blob64 entry point.
function: sqlite3_bind_blob64 ( stmt i a i cb -- i )

\ Call SQLite's sqlite3_bind_double entry point.
function: sqlite3_bind_double ( stmt i %%d -- i )

\ Call SQLite's sqlite3_bind_int entry point.
function: sqlite3_bind_int ( stmt i i -- i )

\ Call SQLite's sqlite3_bind_int64 entry point.
function: sqlite3_bind_int64 ( stmt index n -- i )

\ Call SQLite's sqlite3_bind_null entry point.
function: sqlite3_bind_null ( stmt i -- i )

\ Call SQLite's sqlite3_bind_text entry point.
function: sqlite3_bind_text ( stmt index text bytes destructor -- i )

\ Call SQLite's sqlite3_bind_text16 entry point.
function: sqlite3_bind_text16 ( stmt i a i cb -- i )

\ Call SQLite's sqlite3_bind_text64 entry point.
function: sqlite3_bind_text64 ( stmt i a i cb i -- i )

\ Call SQLite's sqlite3_bind_value entry point.
function: sqlite3_bind_value ( stmt i a -- i )

\ Call SQLite's sqlite3_bind_pointer entry point.
function: sqlite3_bind_pointer ( stmt i a a cb -- i )

\ Call SQLite's sqlite3_bind_zeroblob entry point.
function: sqlite3_bind_zeroblob ( stmt i i -- i )

\ Call SQLite's sqlite3_bind_zeroblob64 entry point.
function: sqlite3_bind_zeroblob64 ( stmt i i -- i )

\ Call SQLite's sqlite3_prepare_v2 entry point.
function: sqlite3_prepare_v2 ( db sql bytes statement tail -- i )

\ Call SQLite's sqlite3_errmsg entry point.
function: sqlite3_errmsg ( db -- a )

\ Call SQLite's sqlite3_reset entry point.
function: sqlite3_reset ( stmt -- i )

\ Call SQLite's sqlite3_clear_bindings entry point.
function: sqlite3_clear_bindings ( stmt -- i )

\ Call SQLite's sqlite3_column_count entry point.
function: sqlite3_column_count ( stmt -- i )

\ Call SQLite's sqlite3_changes entry point.
function: sqlite3_changes ( db -- i )

\ Call SQLite's sqlite3_last_insert_rowid entry point.
function: sqlite3_last_insert_rowid ( db -- n )

\ Call SQLite's sqlite3_libversion entry point.
function: sqlite3_libversion ( -- a )

\ Call SQLite's sqlite3_busy_timeout entry point.
function: sqlite3_busy_timeout ( db ms -- i )

\ SQLite ok constant.
0 constant SQLITE_OK

\ SQLite row constant.
100 constant SQLITE_ROW

\ SQLite done constant.
101 constant SQLITE_DONE

\ SQLite integer constant.
1 constant SQLITE_INTEGER

\ SQLite float constant.
2 constant SQLITE_FLOAT

\ SQLite text constant.
3 constant SQLITE_TEXT

\ SQLite blob constant.
4 constant SQLITE_BLOB

\ SQLite null constant.
5 constant SQLITE_NULL

\ SQLite static constant.
0 constant SQLITE_STATIC

\ SQLite transient constant.
-1 constant SQLITE_TRANSIENT

