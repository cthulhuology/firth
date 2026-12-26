\ In-memory SQLite values and genuine C-to-Forth exec callback checks.

\ SQLite owns the database handle until the test closes it.
variable test-db

\ SQLite owns the prepared statement until finalize.
variable test-stmt

\ Count rows reported by sqlite3_exec through a native Forth callback.
variable test-sql-rows

\ Check the row strings and return zero to continue SQLite's query.
: test-sql-row ( -- status )
    _param_1 1 = test-assert
    _param_2 @ zcount s" 42" compare 0= test-assert
    1 test-sql-rows +! 0 ;

\ Translate test assertion failures into SQLite's callback-abort result.
: test-sql-entry ( -- status )
    ['] test-sql-row catch if 1 then ;

\ C callback used by sqlite3_exec.
callback: test-sql-entry test-sql-cb

\ Require successful statement preparation, binding, and column conversions.
: sqlite-regressions ( -- )
    z" :memory:" test-db sqlite3_open SQLITE_OK = test-assert
    test-db @ z" select ?, ?, ?, ?" -1 test-stmt 0 sqlite3_prepare_v2
    SQLITE_OK = test-assert
    test-stmt @ 1 -5000000001 sqlite3_bind_int64 SQLITE_OK = test-assert
    test-stmt @ 2 -3.25e sqlite3_bind_double SQLITE_OK = test-assert
    test-stmt @ 3 z" firth" 5 SQLITE_TRANSIENT sqlite3_bind_text SQLITE_OK = test-assert
    test-stmt @ 4 sqlite3_bind_null SQLITE_OK = test-assert
    test-stmt @ sqlite3_step SQLITE_ROW = test-assert
    test-stmt @ 0 sqlite3_column_int64 -5000000001 = test-assert
    test-stmt @ 1 sqlite3_column_double -3.25e f= test-assert
    test-stmt @ 2 sqlite3_column_text zcount s" firth" compare 0= test-assert
    test-stmt @ 2 sqlite3_column_bytes 5 = test-assert
    test-stmt @ 3 sqlite3_column_type SQLITE_NULL = test-assert
    test-stmt @ sqlite3_step SQLITE_DONE = test-assert
    test-stmt @ sqlite3_finalize SQLITE_OK = test-assert
    test-db @ z" select 42" test-sql-cb 0 0 sqlite3_exec SQLITE_OK = test-assert
    test-sql-rows @ 1 = test-assert
    test-db @ sqlite3_close SQLITE_OK = test-assert
    ." sqlite regressions passed" cr ;

sqlite-regressions

